# Власний код: відгуки гостей після проживання з модерацією (FR-5)
class CreateReviews < ActiveRecord::Migration[8.1]
  def change
    create_table :reviews do |t|
      t.references :user, null: false, foreign_key: true
      t.references :house, null: false, foreign_key: true
      t.references :booking, null: false, foreign_key: true, index: { unique: true }
      t.integer :rating, null: false
      t.text :body, null: false
      t.string :status, null: false, default: "На модерації"
      t.timestamps
    end
  end
end
