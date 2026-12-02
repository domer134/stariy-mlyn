# Власний код: звернення через форму зворотного зв'язку та відповідь персоналу (FR-6)
class ContactMessage < ApplicationRecord
  STATUSES = ["Нове", "Відповідь надано", "Закрито"].freeze
  SUBJECTS = ["Питання щодо бронювання", "Додаткові послуги", "Трансфер", "Скарга або пропозиція", "Інше"].freeze

  belongs_to :user, optional: true
  belongs_to :replied_by, class_name: "User", optional: true

  before_validation { self.email = email.to_s.strip.downcase }

  validates :name, presence: true, length: { maximum: 100 }
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :phone, format: { with: /\A\+380\d{9}\z/, message: "має бути у форматі +380XXXXXXXXX" }, allow_blank: true
  validates :subject, inclusion: { in: SUBJECTS }
  validates :body, presence: true, length: { minimum: 10, maximum: 2000 }
  validates :status, inclusion: { in: STATUSES }
  validates :reply, presence: true, if: -> { status == "Відповідь надано" }

  scope :fresh, -> { where(status: "Нове") }
  scope :newest_first, -> { order(created_at: :desc) }

  def answer!(text, by:)
    update(reply: text, replied_by: by, replied_at: Time.current, status: "Відповідь надано")
  end
end
