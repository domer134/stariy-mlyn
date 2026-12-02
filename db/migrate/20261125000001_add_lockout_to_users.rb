# Власний код: лічильник невдалих входів і блокування облікового запису (FR-1, NFR безпеки)
class AddLockoutToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :failed_attempts, :integer, null: false, default: 0
    add_column :users, :locked_until, :datetime
  end
end
