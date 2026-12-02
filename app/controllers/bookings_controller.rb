# Власний код: бронювання з сайту — дати, додаткові послуги, трансфер, спосіб оплати (FR-4, FR-7)
class BookingsController < ApplicationController
  def create
    @booking = Booking.new(booking_params.merge(user: current_user, status: "Заявка", source: "Сайт"))
    @booking.select_services(service_quantities)

    saved = false
    # Транзакція з блокуванням будинку: два одночасні запити не займуть ті самі дати
    Booking.transaction do
      @booking.house&.lock!
      saved = @booking.save
    end

    if saved
      remember_booking(@booking)
      if @booking.payment_method == "Карткою онлайн"
        redirect_to new_booking_payment_path(@booking), notice: "Бронювання №#{@booking.id} створено. Внесіть передоплату карткою."
      else
        redirect_to booking_path(@booking), notice: "Заявку №#{@booking.id} надіслано. Менеджер зв'яжеться з вами найближчим часом."
      end
    else
      @house = @booking.house
      @month = (@booking.check_in || Date.current).beginning_of_month
      @busy = @house.busy_dates(@month..@month.end_of_month)
      @services = Service.active.ordered
      @reviews = @house.published_reviews
      render "houses/show", status: :unprocessable_entity
    end
  end

  def show
    @booking = Booking.includes(:house, :payments, booking_services: :service).find(params[:id])
    redirect_to root_path, alert: "Бронювання не знайдено" unless booking_visible?(@booking)
  end

  private

  def booking_params
    params.require(:booking).permit(:house_id, :check_in, :check_out, :guests, :guest_name, :phone, :email, :comment,
                                    :arrival, :arrival_time, :payment_method)
  end
end
