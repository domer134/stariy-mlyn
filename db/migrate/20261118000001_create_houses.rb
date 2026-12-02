# Власний код: міграція таблиці будинків садиби
class CreateHouses < ActiveRecord::Migration[8.1]
  def change
    create_table :houses do |t|
      t.string :name, null: false
      t.string :short, null: false
      t.text :description
      t.integer :capacity, null: false
      t.decimal :price_per_night, precision: 10, scale: 2, null: false
      t.string :theme, null: false, default: "#2E5E4E"
      t.string :ical_token, null: false
      t.integer :position, null: false, default: 0
      t.timestamps
    end
    add_index :houses, :ical_token, unique: true
  end
end
