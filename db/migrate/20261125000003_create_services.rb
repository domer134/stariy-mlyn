# Власний код: додаткові послуги садиби — чан, лазня, сніданки, прокат (FR-2, FR-4)
class CreateServices < ActiveRecord::Migration[8.1]
  def change
    create_table :services do |t|
      t.string :name, null: false
      t.text :description
      t.decimal :price, precision: 10, scale: 2, null: false
      t.string :unit, null: false, default: "за раз"
      t.integer :position, null: false, default: 0
      t.boolean :active, null: false, default: true
      t.timestamps
    end
    add_index :services, :name, unique: true
  end
end
