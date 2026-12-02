# Власний код: модель бронювання — дати, послуги, трансфер, оплата, історія статусів (FR-4, FR-7..FR-9)
class Booking < ApplicationRecord
  STATUSES = ["Заявка", "Підтверджено", "Проживання", "Завершено", "Скасовано"].freeze
  ACTIVE = ["Заявка", "Підтверджено", "Проживання"].freeze # займають дати в календарі
  SOURCES = ["Сайт", "Телефон", "Месенджер", "Booking.com"].freeze
  # Дозволені переходи між статусами під час обробки бронювання
  TRANSITIONS = {
    "Заявка" => ["Підтверджено", "Скасовано"],
    "Підтверджено" => ["Проживання", "Скасовано"],
    "Проживання" => ["Завершено"],
    "Завершено" => [],
    "Скасовано" => []
  }.freeze
  # Спосіб прибуття і вартість трансферу, грн
  ARRIVALS = {
    "Самостійно" => 0,
    "Трансфер від вокзалу Коломиї" => 600,
    "Трансфер з Івано-Франківська" => 1500
  }.freeze
  PAYMENT_METHODS = ["На місці", "Карткою онлайн"].freeze
  PREPAYMENT_SHARE = BigDecimal("0.3") # передоплата — 30 % вартості

  attr_accessor :changed_by # хто змінює статус (для історії)

  belongs_to :house
  belongs_to :user, optional: true # гість подає заявку без реєстрації
  has_many :payments, -> { order(:paid_on, :id) }, dependent: :destroy
  has_many :booking_services, dependent: :destroy
  has_many :services, through: :booking_services
  has_many :status_changes, -> { order(:created_at, :id) }, class_name: "BookingStatusChange", dependent: :destroy
  has_one :review, dependent: :destroy

  before_validation { self.phone = phone.to_s.gsub(/[\s\-()]/, "") }
  before_validation { self.arrival_cost = ARRIVALS.fetch(arrival, 0) }
  before_validation :calculate_total, if: -> { total.to_d.zero? }

  validates :guest_name, presence: true, length: { maximum: 100 }
  validates :phone, format: { with: /\A\+380\d{9}\z/, message: "має бути у форматі +380XXXXXXXXX" }
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
  validates :check_in, :check_out, presence: true
  validates :guests, numericality: { only_integer: true, greater_than: 0 }
  validates :status, inclusion: { in: STATUSES }
  validates :source, inclusion: { in: SOURCES }
  validates :arrival, inclusion: { in: ARRIVALS.keys }
  validates :payment_method, inclusion: { in: PAYMENT_METHODS }
  validates :arrival_time, presence: { message: "потрібен для трансферу" }, if: :transfer?
  validates :arrival_time, format: { with: /\A([01]\d|2[0-3]):[0-5]\d\z/, message: "має бути у форматі ГГ:ХХ" },
                           allow_blank: true
  validate :dates_order
  validate :not_in_past, on: :create, if: -> { source == "Сайт" }
  validate :fits_house
  validate :house_is_free
  validate :allowed_transition, on: :update

  after_save :log_status_change, if: -> { previously_new_record? || saved_change_to_status? }

  scope :active, -> { where(status: ACTIVE) }
  scope :overlapping, ->(house, from, to) { active.where(house: house).where("check_in < ? AND check_out > ?", to, from) }
  scope :search, ->(q) { where("guest_name LIKE :q OR phone LIKE :q", q: "%#{sanitize_sql_like(q)}%") }

  # Обрані послуги з форми: { "id послуги" => кількість }; нульова кількість — послугу не обрано
  def select_services(quantities)
    quantities.to_h.each do |service_id, quantity|
      quantity = quantity.to_i
      next unless quantity.positive?
      service = Service.active.find_by(id: service_id)
      booking_services.build(service: service, quantity: quantity, price: service.price) if service
    end
  end

  def nights
    return 0 unless check_in && check_out
    (check_out - check_in).to_i
  end

  def transfer?
    arrival.present? && arrival != "Самостійно"
  end

  def accommodation_cost
    house && nights.positive? ? house.price_for(nights) : 0
  end

  def services_cost
    booking_services.sum { |bs| (bs.price || bs.service&.price).to_d * bs.quantity.to_i }
  end

  def paid
    payments.sum(&:amount)
  end

  def due
    total - paid
  end

  # Сума передоплати карткою: 30 % вартості, округлено до гривні, мінус уже сплачене
  def prepayment_amount
    [(total * PREPAYMENT_SHARE).round(0) - paid, 0].max
  end

  def online_payment_possible?
    status.in?(["Заявка", "Підтверджено"]) && prepayment_amount.positive?
  end

  # Відгук може залишити лише клієнт, який завершив проживання, і лише один раз
  def reviewable_by?(person)
    person.present? && user_id == person.id && status == "Завершено" && review.nil?
  end

  def next_statuses
    TRANSITIONS.fetch(status, [])
  end

  private

  # Вартість = ночі × ціна будинку + додаткові послуги + трансфер; менеджер може змінити її вручну
  def calculate_total
    self.total = accommodation_cost + services_cost + arrival_cost.to_d if house && nights.positive?
  end

  def dates_order
    return unless check_in && check_out
    errors.add(:check_out, "має бути пізніше за дату заїзду") if check_out <= check_in
  end

  def not_in_past
    errors.add(:check_in, "не може бути в минулому") if check_in && check_in < Date.current
  end

  def fits_house
    return unless house && guests
    errors.add(:guests, "більше, ніж місць у будинку (#{house.capacity})") if guests > house.capacity
  end

  # Два активні бронювання одного будинку не можуть перетинатися
  def house_is_free
    return unless house && check_in && check_out && check_out > check_in && status.in?(ACTIVE)
    errors.add(:base, "Будинок «#{house.name}» на ці дати вже зайнятий") unless house.available?(check_in, check_out, except: id)
  end

  def allowed_transition
    return unless will_save_change_to_status?
    from = status_in_database
    return if TRANSITIONS.fetch(from, []).include?(status)
    errors.add(:status, "не можна змінити з «#{from}» на «#{status}»")
  end

  def log_status_change
    from = previously_new_record? ? nil : saved_change_to_status.first
    status_changes.create!(from_status: from, to_status: status, user: changed_by)
  end
end
