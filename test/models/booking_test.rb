# Власний код: модульні тести моделі Booking — вартість, послуги, трансфер, перетин дат, статуси (FR-4, FR-7, FR-9)
require "test_helper"

class BookingTest < ActiveSupport::TestCase
  setup do
    @house = create_house(price_per_night: 3000, capacity: 6)
    @chan = create_service(name: "Чан", price: 1500)
    @breakfast = create_service(name: "Сніданок", price: 200, unit: "на особу")
  end

  test "вартість = ночі × ціна + послуги + трансфер" do
    booking = Booking.new(house: @house, check_in: Date.current + 5, check_out: Date.current + 8, guests: 4,
                          guest_name: "Тест", phone: "+380671234567", source: "Сайт",
                          arrival: "Трансфер від вокзалу Коломиї", arrival_time: "12:00")
    booking.select_services(@chan.id => 1, @breakfast.id => 4)
    assert booking.save
    assert_equal 9000, booking.accommodation_cost
    assert_equal 2300, booking.services_cost
    assert_equal 600, booking.arrival_cost
    assert_equal 11_900, booking.total
    assert_equal 3570, booking.prepayment_amount
  end

  test "ціна послуги фіксується на момент бронювання" do
    booking = create_booking(house: @house)
    booking.booking_services.create!(service: @chan, quantity: 1)
    @chan.update!(price: 2000)
    assert_equal 1500, booking.booking_services.first.price
  end

  test "нульова кількість означає, що послугу не обрано" do
    booking = Booking.new(house: @house)
    booking.select_services(@chan.id => "0", @breakfast.id => "2")
    assert_equal [@breakfast.id], booking.booking_services.map(&:service_id)
  end

  test "два активні бронювання одного будинку не можуть перетинатися" do
    create_booking(house: @house, from: Date.current + 10, nights: 3)
    overlap = Booking.new(house: @house, check_in: Date.current + 11, check_out: Date.current + 14, guests: 2,
                          guest_name: "Інший", phone: "+380671234567", source: "Сайт")
    assert_not overlap.valid?
    assert_match "вже зайнятий", overlap.errors[:base].first
  end

  test "скасоване бронювання звільняє дати" do
    first = create_booking(house: @house, from: Date.current + 10, nights: 3)
    first.update!(status: "Скасовано")
    assert @house.available?(Date.current + 10, Date.current + 13)
  end

  test "гостей не може бути більше, ніж місць у будинку" do
    booking = Booking.new(house: @house, check_in: Date.current + 3, check_out: Date.current + 4, guests: 9,
                          guest_name: "Тест", phone: "+380671234567")
    assert_not booking.valid?
    assert booking.errors[:guests].any?
  end

  test "заявка з сайту не може починатися в минулому" do
    booking = Booking.new(house: @house, check_in: Date.current - 1, check_out: Date.current + 1, guests: 2,
                          guest_name: "Тест", phone: "+380671234567", source: "Сайт")
    assert_not booking.valid?
    assert booking.errors[:check_in].any?
  end

  test "для трансферу потрібен час прибуття у форматі ГГ:ХХ" do
    booking = Booking.new(house: @house, check_in: Date.current + 3, check_out: Date.current + 4, guests: 2,
                          guest_name: "Тест", phone: "+380671234567", arrival: "Трансфер з Івано-Франківська")
    assert_not booking.valid?
    booking.arrival_time = "25:00"
    assert_not booking.valid?
    booking.arrival_time = "18:30"
    assert booking.valid?
  end

  test "статус змінюється лише за дозволеними переходами" do
    booking = create_booking(house: @house)
    assert_not booking.update(status: "Завершено")
    assert booking.reload.update(status: "Підтверджено")
    assert booking.update(status: "Проживання")
    assert booking.update(status: "Завершено")
    assert_not booking.update(status: "Скасовано")
  end

  test "кожна зміна статусу записується в історію з автором" do
    manager = create_user(role: "manager")
    booking = create_booking(house: @house)
    booking.changed_by = manager
    booking.update!(status: "Підтверджено")
    changes = booking.status_changes.reload
    assert_equal [nil, "Заявка"], [changes.first.from_status, changes.first.to_status]
    assert_equal ["Заявка", "Підтверджено", manager], [changes.last.from_status, changes.last.to_status, changes.last.user]
  end
end
