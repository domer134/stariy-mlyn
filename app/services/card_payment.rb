# Власний код: демонстраційна оплата передоплати карткою (FR-8).
# Реального списання немає: сервіс перевіряє дані картки й записує оплату.
# Номер картки і CVV ніде не зберігаються, у базу потрапляють лише останні 4 цифри.
class CardPayment
  Result = Struct.new(:success?, :error, :payment)
  DECLINED_SUFFIX = "0002" # тестова картка, для якої «банк» відмовляє

  def initialize(booking, number:, expiry:, cvv:, holder:)
    @booking = booking
    @number = number.to_s.gsub(/\D/, "")
    @expiry = expiry.to_s.strip
    @cvv = cvv.to_s.strip
    @holder = holder.to_s.strip
  end

  def call
    error = validation_error
    return Result.new(false, error, nil) if error
    return Result.new(false, "Банк відхилив оплату. Спробуйте іншу картку.", nil) if @number.end_with?(DECLINED_SUFFIX)

    amount = @booking.prepayment_amount
    payment = nil
    Booking.transaction do
      payment = @booking.payments.create!(amount: amount, paid_on: Date.current, kind: "Передоплата",
                                          pay_method: "Картка", card_last4: @number.last(4))
      @booking.update!(payment_method: "Карткою онлайн")
    end
    Result.new(true, nil, payment)
  rescue ActiveRecord::RecordInvalid => e
    Result.new(false, e.record.errors.full_messages.to_sentence, nil)
  end

  private

  def validation_error
    return "Передоплату за цим бронюванням уже внесено" unless @booking.online_payment_possible?
    return "Номер картки має містити 16 цифр" unless @number.match?(/\A\d{16}\z/)
    return "Номер картки введено з помилкою" unless luhn_valid?(@number)
    return "Термін дії картки має бути у форматі ММ/РР" unless @expiry.match?(%r{\A(0[1-9]|1[0-2])/\d{2}\z})
    return "Термін дії картки минув" if expired?
    return "CVV має містити 3 цифри" unless @cvv.match?(/\A\d{3}\z/)
    return "Вкажіть ім'я власника картки" if @holder.blank?
    nil
  end

  # Алгоритм Луна: контрольна сума номера банківської картки
  def luhn_valid?(digits)
    sum = digits.reverse.chars.each_with_index.sum do |ch, i|
      d = ch.to_i
      next d if i.even?
      d *= 2
      d > 9 ? d - 9 : d
    end
    (sum % 10).zero?
  end

  def expired?
    month, year = @expiry.split("/").map(&:to_i)
    Date.new(2000 + year, month, 1).end_of_month < Date.current
  end
end
