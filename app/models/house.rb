# Власний код: модель будинку садиби з фото, характеристиками й відгуками (FR-2, FR-3)
class House < ApplicationRecord
  has_many :bookings, dependent: :restrict_with_error
  has_many :reviews, dependent: :destroy
  has_many_attached :photos # фото будинку завантажує менеджер (Active Storage)

  validates :name, :short, presence: true
  validates :name, uniqueness: true
  validates :capacity, :bedrooms, numericality: { only_integer: true, greater_than: 0 }
  validates :area, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true
  validates :price_per_night, numericality: { greater_than: 0 }
  validate :photos_are_images

  # Секретний токен для посилання iCal, за яким Booking.com забирає зайняті дати
  before_validation(on: :create) { self.ical_token ||= SecureRandom.hex(16) }

  scope :ordered, -> { order(:position, :name) }
  scope :published, -> { where(published: true) }
  scope :for_guests, ->(n) { where("capacity >= ?", n) }
  scope :max_price, ->(price) { where("price_per_night <= ?", price) }

  # Зручності зберігаються текстом, по одній на рядок
  def amenity_list
    amenities.to_s.lines.map(&:strip).reject(&:blank?)
  end

  # Чи вільний будинок на ці дати
  def available?(check_in, check_out, except: nil)
    !Booking.overlapping(self, check_in, check_out).where.not(id: except).exists?
  end

  # Дати, коли будинок зайнятий (ночі від заїзду до дня перед виїздом), без даних гостей
  def busy_dates(range)
    bookings.active.where("check_in <= ? AND check_out > ?", range.last, range.first)
            .flat_map { |b| (b.check_in...b.check_out).to_a }
            .select { |d| range.cover?(d) }.to_set
  end

  def price_for(nights)
    price_per_night * nights
  end

  def published_reviews
    reviews.published.includes(:user).order(created_at: :desc)
  end

  def average_rating
    reviews.published.average(:rating)&.round(1)
  end

  private

  def photos_are_images
    photos.each do |photo|
      next if photo.blob.content_type.in?(%w[image/jpeg image/png image/webp])
      errors.add(:photos, "мають бути у форматі JPG, PNG або WebP")
    end
  end
end
