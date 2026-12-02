# Власний код: тести сервісу демонстраційної оплати карткою (FR-8)
require "test_helper"

class CardPaymentTest < ActiveSupport::TestCase
  setup do
    @booking = create_booking(house: create_house(price_per_night: 2000), nights: 3) # 6 000 грн
  end

  def pay(number, expiry: "12/30", cvv: "123", holder: "IVAN PETRENKO")
    CardPayment.new(@booking, number: number, expiry: expiry, cvv: cvv, holder: holder).call
  end

  test "успішна оплата вносить 30 % і зберігає лише останні 4 цифри" do
    result = pay("4111 1111 1111 1111")
    assert result.success?
    payment = @booking.payments.reload.first
    assert_equal [1800, "Картка", "1111"], [payment.amount, payment.pay_method, payment.card_last4]
    assert_equal "Карткою онлайн", @booking.reload.payment_method
  end

  test "номер із помилкою за алгоритмом Луна відхиляється" do
    result = pay("4111 1111 1111 1112")
    assert_not result.success?
    assert_match "помилкою", result.error
  end

  test "прострочена картка й неправильний CVV відхиляються" do
    assert_match "минув", pay("4111111111111111", expiry: "01/20").error
    assert_match "CVV", pay("4111111111111111", cvv: "12").error
  end

  test "тестова картка 0002 імітує відмову банку, оплата не записується" do
    result = pay("4000 0000 0000 0002")
    assert_not result.success?
    assert_match "відхилив", result.error
    assert_empty @booking.payments.reload
  end

  test "повторна передоплата неможлива" do
    assert pay("4111111111111111").success?
    assert_match "уже внесено", pay("4111111111111111").error
  end
end
