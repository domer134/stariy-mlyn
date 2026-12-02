# Власний код: модульні тести відгуків, звернень і оплат (FR-5, FR-6, FR-8)
require "test_helper"

class ReviewAndMessageTest < ActiveSupport::TestCase
  setup do
    @user = create_user
    @booking = create_booking(user: @user)
  end

  def finish(booking)
    %w[Підтверджено Проживання Завершено].each { |st| booking.update!(status: st) }
  end

  test "відгук неможливий до завершення проживання" do
    review = Review.new(user: @user, booking: @booking, rating: 5, body: "Дуже гарний будинок і природа")
    assert_not review.valid?
    assert_not @booking.reviewable_by?(@user)
  end

  test "відгук після власного завершеного проживання іде на модерацію" do
    finish(@booking)
    assert @booking.reviewable_by?(@user)
    review = Review.create!(user: @user, booking: @booking, rating: 4, body: "Тихо, затишно, все чисто")
    assert_equal "На модерації", review.status
    assert_equal @booking.house, review.house
    assert_not @booking.reload.reviewable_by?(@user)
  end

  test "оцінка має бути від 1 до 5, а відгук — не коротший за 10 символів" do
    finish(@booking)
    review = Review.new(user: @user, booking: @booking, rating: 6, body: "Коротко")
    assert_not review.valid?
    assert review.errors[:rating].any?
    assert review.errors[:body].any?
  end

  test "чужий завершений візит не дає права на відгук" do
    finish(@booking)
    stranger = create_user
    assert_not @booking.reviewable_by?(stranger)
    assert_not Review.new(user: stranger, booking: @booking, rating: 5, body: "Чужий відгук на чужий візит").valid?
  end

  test "звернення перевіряє email і тему, а відповідь змінює статус" do
    message = ContactMessage.new(name: "Гість", email: "bad", subject: "Невідома тема", body: "Коротко")
    assert_not message.valid?
    message = ContactMessage.create!(name: "Гість", email: "Guest@Example.com", subject: "Трансфер",
                                     body: "Чи можна трансфер увечері?")
    assert_equal "guest@example.com", message.email
    manager = create_user(role: "manager")
    assert message.answer!("Так, о 21:00 зустрінемо.", by: manager)
    assert_equal ["Відповідь надано", manager], [message.status, message.replied_by]
  end

  test "оплата не може перевищувати залишок до сплати" do
    payment = @booking.payments.build(amount: @booking.total + 1, paid_on: Date.current, kind: "Передоплата")
    assert_not payment.valid?
    assert payment.errors[:amount].any?
  end
end
