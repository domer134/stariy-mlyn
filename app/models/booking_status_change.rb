# Власний код: запис історії зміни статусу бронювання (FR-9)
class BookingStatusChange < ApplicationRecord
  belongs_to :booking
  belongs_to :user, optional: true # зміни, зроблені системою, не мають автора

  validates :to_status, inclusion: { in: Booking::STATUSES }
end
