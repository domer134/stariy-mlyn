# Власний код: відгук гостя після завершеного проживання, публікується після модерації (FR-5)
class Review < ApplicationRecord
  STATUSES = ["На модерації", "Опубліковано", "Відхилено"].freeze

  belongs_to :user
  belongs_to :house
  belongs_to :booking

  before_validation { self.house ||= booking&.house }

  validates :rating, numericality: { only_integer: true, in: 1..5 }
  validates :body, presence: true, length: { minimum: 10, maximum: 1000 }
  validates :status, inclusion: { in: STATUSES }
  validates :booking_id, uniqueness: { message: "вже має відгук" }
  validate :booking_finished_by_author, on: :create

  scope :published, -> { where(status: "Опубліковано") }
  scope :pending, -> { where(status: "На модерації") }

  private

  def booking_finished_by_author
    return unless booking
    unless booking.user_id == user_id && booking.status == "Завершено"
      errors.add(:base, "Відгук можна залишити лише після власного завершеного проживання")
    end
  end
end
