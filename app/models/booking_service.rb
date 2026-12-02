# Власний код: послуга в бронюванні; ціну зафіксовано на момент бронювання (FR-4)
class BookingService < ApplicationRecord
  MAX_QUANTITY = 20

  belongs_to :booking
  belongs_to :service

  before_validation { self.price ||= service&.price }

  validates :quantity, numericality: { only_integer: true, greater_than: 0, less_than_or_equal_to: MAX_QUANTITY }
  validates :price, numericality: { greater_than: 0 }
  validates :service_id, uniqueness: { scope: :booking_id }

  def amount
    price * quantity
  end
end
