# Власний код: спосіб прибуття (трансфер) і спосіб оплати бронювання (FR-7, FR-8)
class AddArrivalAndPaymentToBookings < ActiveRecord::Migration[8.1]
  def change
    add_column :bookings, :arrival, :string, null: false, default: "Самостійно"
    add_column :bookings, :arrival_cost, :decimal, precision: 10, scale: 2, null: false, default: 0
    add_column :bookings, :arrival_time, :string
    add_column :bookings, :payment_method, :string, null: false, default: "На місці"
    add_column :payments, :pay_method, :string, null: false, default: "Готівка"
    add_column :payments, :card_last4, :string
  end
end
