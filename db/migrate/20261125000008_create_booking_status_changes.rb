# Власний код: історія змін статусу бронювання — хто і коли змінив (FR-9)
class CreateBookingStatusChanges < ActiveRecord::Migration[8.1]
  def change
    create_table :booking_status_changes do |t|
      t.references :booking, null: false, foreign_key: true
      t.references :user, foreign_key: true
      t.string :from_status
      t.string :to_status, null: false
      t.datetime :created_at, null: false
    end
  end
end
