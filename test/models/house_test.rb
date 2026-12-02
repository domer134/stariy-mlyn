# Власний код: модульні тести моделі House — зайнятість, фото, зручності (FR-2, FR-3)
require "test_helper"

class HouseTest < ActiveSupport::TestCase
  test "зайняті дати — ночі від заїзду до дня перед виїздом" do
    house = create_house
    create_booking(house: house, from: Date.current + 10, nights: 2)
    busy = house.busy_dates(Date.current..Date.current + 30)
    assert_equal [Date.current + 10, Date.current + 11].to_set, busy
    assert house.available?(Date.current + 12, Date.current + 14)
  end

  test "до фото приймаються лише зображення" do
    house = create_house
    house.photos.attach(io: file_fixture("note.txt").open, filename: "note.txt", content_type: "text/plain")
    assert_not house.valid?
    assert house.errors[:photos].any?
  end

  test "фото JPG прикріплюється до будинку" do
    house = create_house
    house.photos.attach(io: file_fixture("house.jpg").open, filename: "house.jpg", content_type: "image/jpeg")
    assert house.valid?
    assert_equal 1, house.photos.count
  end

  test "зручності розбиваються на список по рядках" do
    house = create_house(amenities: "Камін\n\nWi-Fi\n  Тераса  ")
    assert_equal ["Камін", "Wi-Fi", "Тераса"], house.amenity_list
  end

  test "фільтри каталогу за кількістю гостей і ціною" do
    small = create_house(capacity: 2, price_per_night: 1500)
    big = create_house(capacity: 8, price_per_night: 4000)
    assert_equal [big], House.where(id: [small, big]).for_guests(5).to_a
    assert_equal [small], House.where(id: [small, big]).max_price(2000).to_a
  end
end
