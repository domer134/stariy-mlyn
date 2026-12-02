# Власний код: інтеграційні тести відгуків, зворотного зв'язку та обробки бронювань (FR-5, FR-6, FR-9)
require "test_helper"

class FeedbackFlowTest < ActionDispatch::IntegrationTest
  setup do
    @client = create_user
    @manager = create_user(role: "manager")
    @booking = create_booking(user: @client)
  end

  test "менеджер проводить бронювання статусами, а клієнт після виїзду залишає відгук" do
    sign_in(@manager)
    %w[Підтверджено Проживання Завершено].each do |status|
      patch admin_booking_path(@booking), params: { booking: { status: status } }
      assert_redirected_to admin_booking_path(@booking)
    end
    assert_equal 4, @booking.status_changes.count
    delete logout_path

    sign_in(@client)
    post booking_review_path(@booking), params: { review: { rating: 5, body: "Найкращий відпочинок у Карпатах!" } }
    assert_redirected_to account_path
    review = @booking.reload.review
    assert_equal "На модерації", review.status

    get house_path(@booking.house)
    assert_no_match "Найкращий відпочинок", response.body
    delete logout_path

    sign_in(@manager)
    patch admin_review_path(review), params: { review: { status: "Опубліковано" } }
    get house_path(@booking.house)
    assert_match "Найкращий відпочинок", response.body
  end

  test "недозволений перехід статусу не зберігається" do
    sign_in(@manager)
    patch admin_booking_path(@booking), params: { booking: { status: "Завершено" } }
    assert_response :unprocessable_entity
    assert_equal "Заявка", @booking.reload.status
  end

  test "звернення клієнта отримує відповідь, яку видно в кабінеті" do
    sign_in(@client)
    post contact_messages_path, params: { contact_message: { name: @client.name, email: @client.email,
                                                             subject: "Додаткові послуги", body: "Чи є у вас прокат велосипедів?" } }
    assert_redirected_to root_path
    message = ContactMessage.last
    assert_equal @client, message.user
    delete logout_path

    sign_in(@manager)
    patch admin_contact_message_path(message), params: { contact_message: { reply: "Так, 400 грн за добу." } }
    assert_equal "Відповідь надано", message.reload.status
    delete logout_path

    sign_in(@client)
    get account_path
    assert_match "Так, 400 грн за добу.", response.body
  end

  test "менеджер додає будинок із фото" do
    sign_in(@manager)
    assert_difference -> { House.count } do
      post admin_houses_path, params: { house: { name: "Лісова хата", short: "Новий будинок", capacity: 4, bedrooms: 1,
                                                 price_per_night: 2200, published: "1",
                                                 photos: [fixture_file_upload("house.jpg", "image/jpeg")] } }
    end
    assert_redirected_to admin_houses_path
    assert_equal 1, House.find_by(name: "Лісова хата").photos.count
  end
end
