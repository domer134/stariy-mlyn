# Власний код: онлайн-передоплата карткою в демонстраційному режимі (FR-8)
class PaymentsController < ApplicationController
  before_action :load_booking

  def new
    redirect_to booking_path(@booking), alert: "Передоплату за цим бронюванням уже внесено" unless @booking.online_payment_possible?
  end

  def create
    card = params.require(:card)
    result = CardPayment.new(@booking, number: card[:number], expiry: card[:expiry], cvv: card[:cvv], holder: card[:holder]).call
    if result.success?
      redirect_to booking_path(@booking),
                  notice: "Передоплату #{helpers.money(result.payment.amount)} внесено карткою •••• #{result.payment.card_last4}"
    else
      flash.now[:alert] = result.error
      render :new, status: :unprocessable_entity
    end
  end

  private

  def load_booking
    @booking = Booking.includes(:house, :payments).find(params[:booking_id])
    redirect_to root_path, alert: "Бронювання не знайдено" unless booking_visible?(@booking)
  end
end
