# Власний код: міграція таблиці оплат (FR-028)
class CreatePayments < ActiveRecord::Migration[8.1]
  def change
    create_table :payments do |t|
      t.references :booking, null: false, foreign_key: true
      t.decimal :amount, precision: 10, scale: 2, null: false
      t.date :paid_on, null: false
      t.string :kind, null: false, default: "Передоплата"
      t.timestamps
    end
  end
end
