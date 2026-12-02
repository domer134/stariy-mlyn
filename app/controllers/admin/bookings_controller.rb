# Власний код: обробка бронювань — список, пошук, створення менеджером, зміна статусу з історією (FR-9)
module Admin
  class BookingsController < BaseController
    def index
      @status = params[:status].presence_in(Booking::STATUSES)
      scope = Booking.includes(:house, :payments).order(check_in: :desc)
      scope = scope.where(status: @status) if @status
      scope = scope.search(params[:q].strip) if params[:q].present?
      @bookings = scope
      @counts = Booking.group(:status).count
    end

    def new
      @booking = Booking.new(house_id: params[:house_id], source: "Телефон", guests: 2,
                             check_in: params[:check_in], check_out: params[:check_out])
      @services = Service.active.ordered
    end

    def create
      @booking = Booking.new(booking_params.merge(status: "Підтверджено"))
      @booking.changed_by = current_user
      @booking.select_services(service_quantities)
      saved = false
      Booking.transaction do
        @booking.house&.lock!
        saved = @booking.save
      end
      if saved
        redirect_to admin_booking_path(@booking), notice: "Бронювання №#{@booking.id} створено"
      else
        @services = Service.active.ordered
        render :new, status: :unprocessable_entity
      end
    end

    def show
      @booking = Booking.includes(:house, :user, :payments, booking_services: :service, status_changes: :user).find(params[:id])
      @payment = Payment.new(paid_on: Date.current, kind: @booking.paid.zero? ? "Передоплата" : "Доплата")
    end

    def update
      @booking = Booking.find(params[:id])
      @booking.changed_by = current_user
      if @booking.update(params.require(:booking).permit(:status, :total, :comment))
        redirect_to admin_booking_path(@booking), notice: "Бронювання №#{@booking.id} оновлено"
      else
        @payment = Payment.new(paid_on: Date.current)
        render :show, status: :unprocessable_entity
      end
    end

    private

    def booking_params
      params.require(:booking).permit(:house_id, :check_in, :check_out, :guests, :guest_name, :phone, :email,
                                      :source, :total, :comment, :arrival, :arrival_time)
    end
  end
end
