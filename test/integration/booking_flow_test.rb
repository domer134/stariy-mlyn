# Власний код: інтеграційні тести каталогу, бронювання з послугами й трансфером та оплати (FR-3, FR-4, FR-7, FR-8)
require "test_helper"

class BookingFlowTest < ActionDispatch::IntegrationTest
  setup do
    @house = create_house(name: "Старий Млин", price_per_night: 3500, capacity: 8)
    @chan = create_service(name: "Чан", price: 1500)
    @from = Date.current + 20
  end

  def booking_params(extra = {})
    { booking: { house_id: @house.id, check_in: @from, check_out: @from + 2, guests: 4, guest_name: "Марія Тест",
                 phone: "+380501234567", arrival: "Самостійно", payment_method: "На місці" }.merge(extra) }
  end

  test "каталог показує будинки й вільні на дати будинки" do
    get houses_path(check_in: @from, check_out: @from + 2, guests: 4)
    assert_response :success
    assert_match "Старий Млин", response.body
    assert_match "Вільних будинків", response.body
  end

  test "гість бронює будинок із послугою і трансфером без реєстрації" do
    assert_difference -> { Booking.count } => 1, -> { BookingService.count } => 1 do
      post bookings_path, params: booking_params(arrival: "Трансфер з Івано-Франківська", arrival_time: "15:00")
                                    .merge(services: { @chan.id => "1" })
    end
    booking = Booking.last
    assert_redirected_to booking_path(booking)
    assert_equal 7000 + 1500 + 1500, booking.total
    follow_redirect!
    assert_match "Трансфер з Івано-Франківська", response.body
  end

  test "зайняті дати не можна забронювати вдруге" do
    create_booking(house: @house, from: @from, nights: 3)
    assert_no_difference -> { Booking.count } do
      post bookings_path, params: booking_params
    end
    assert_response :unprocessable_entity
    assert_match "вже зайнятий", response.body
  end

  test "при оплаті карткою гостя переадресовує на форму оплати, після оплати видно передоплату" do
    post bookings_path, params: booking_params(payment_method: "Карткою онлайн")
    booking = Booking.last
    assert_redirected_to new_booking_payment_path(booking)
    post booking_payment_path(booking), params: { card: { number: "4111 1111 1111 1111", expiry: "11/30", cvv: "321", holder: "MARIA" } }
    assert_redirected_to booking_path(booking)
    assert_equal 2100, booking.reload.paid
  end

  test "чуже бронювання не відкривається" do
    booking = create_booking(house: @house)
    get booking_path(booking)
    assert_redirected_to root_path
  end
end
