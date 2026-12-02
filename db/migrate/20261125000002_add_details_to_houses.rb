# Власний код: характеристики будинку для каталогу (FR-2, FR-3)
class AddDetailsToHouses < ActiveRecord::Migration[8.1]
  def change
    add_column :houses, :bedrooms, :integer, null: false, default: 1
    add_column :houses, :area, :integer
    add_column :houses, :amenities, :text
    add_column :houses, :published, :boolean, null: false, default: true
  end
end
