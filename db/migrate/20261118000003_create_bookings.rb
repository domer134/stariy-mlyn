# Власний код: міграція таблиці бронювань (UC-05, FR-023..FR-027)
class CreateBookings < ActiveRecord::Migration[8.1]
  def change
    create_table :bookings do |t|
      t.references :house, null: false, foreign_key: true
      t.references :user, foreign_key: true # гість може забронювати без реєстрації
      t.string :guest_name, null: false
      t.string :phone, null: false
      t.string :email
      t.date :check_in, null: false
      t.date :check_out, null: false
      t.integer :guests, null: false, default: 1
      t.string :status, null: false, default: "Заявка"
      t.string :source, null: false, default: "Сайт"
      t.decimal :total, precision: 10, scale: 2, null: false, default: 0
      t.text :comment
      t.timestamps
    end
    add_index :bookings, [:house_id, :check_in]
  end
end
