# Власний код: облік передоплати й доплати за бронюванням, внесених на місці (FR-8)
module Admin
  class PaymentsController < BaseController
    def create
      booking = Booking.find(params[:booking_id])
      payment = booking.payments.build(params.require(:payment).permit(:amount, :paid_on, :kind, :pay_method))
      if payment.save
        redirect_to admin_booking_path(booking), notice: "Оплату #{helpers.money(payment.amount)} записано"
      else
        redirect_to admin_booking_path(booking), alert: payment.errors.full_messages.to_sentence
      end
    end
  end
end
