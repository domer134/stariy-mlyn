# Власний код: модель оплати бронювання — передоплата або доплата готівкою, карткою чи переказом (FR-8)
class Payment < ApplicationRecord
  KINDS = ["Передоплата", "Доплата"].freeze
  METHODS = ["Готівка", "Картка", "Переказ"].freeze

  belongs_to :booking

  validates :amount, numericality: { greater_than: 0 }
  validates :paid_on, presence: true
  validates :kind, inclusion: { in: KINDS }
  validates :pay_method, inclusion: { in: METHODS }
  validates :card_last4, format: { with: /\A\d{4}\z/ }, allow_nil: true
  validate :not_more_than_due

  private

  def not_more_than_due
    return unless booking && amount
    remaining = booking.total - Payment.where(booking_id: booking.id).where.not(id: id).sum(:amount)
    errors.add(:amount, "більша за залишок до сплати") if amount > remaining
  end
end
