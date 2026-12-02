# Власний код: звернення через форму зворотного зв'язку та відповіді персоналу (FR-6)
class CreateContactMessages < ActiveRecord::Migration[8.1]
  def change
    create_table :contact_messages do |t|
      t.references :user, foreign_key: true
      t.string :name, null: false
      t.string :email, null: false
      t.string :phone
      t.string :subject, null: false
      t.text :body, null: false
      t.string :status, null: false, default: "Нове"
      t.text :reply
      t.datetime :replied_at
      t.references :replied_by, foreign_key: { to_table: :users }
      t.timestamps
    end
  end
end
