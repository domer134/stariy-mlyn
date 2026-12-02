# Власний код: звіти адміністратора — доходи, завантаження будинків, джерела бронювань, послуги (FR-10)
module Admin
  class ReportsController < BaseController
    before_action :require_admin

    def index
      @from = parse(params[:from]) || Date.current.beginning_of_month
      @to = parse(params[:to]) || Date.current.end_of_month
      @from, @to = @to, @from if @from > @to
      period = @from..@to
      days = period.count

      @payments = Payment.where(paid_on: period)
      @income = @payments.sum(:amount)
      @income_by_method = @payments.group(:pay_method).sum(:amount)

      bookings = Booking.where.not(status: "Скасовано").where("check_in <= ? AND check_out > ?", @to, @from)
      @occupancy = House.ordered.map do |house|
        nights = bookings.select { |b| b.house_id == house.id }
                         .sum { |b| ([b.check_out, @to + 1].min - [b.check_in, @from].max).to_i }
        [house, nights, (100.0 * nights / days).round]
      end
      @by_source = bookings.group(:source).count
      @services = BookingService.joins(:booking, :service).merge(bookings)
                                .group("services.name").sum("booking_services.price * booking_services.quantity")
    end

    private

    def parse(value)
      Date.iso8601(value.to_s)
    rescue ArgumentError
      nil
    end
  end
end
