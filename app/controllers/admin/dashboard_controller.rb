# Власний код: панель персоналу — нові заявки, заїзди, звернення, відгуки, зайнятість і дохід (FR-9)
module Admin
  class DashboardController < BaseController
    def index
      today = Date.current
      month = today.beginning_of_month..today.end_of_month
      @requests = Booking.where(status: "Заявка").includes(:house).order(:check_in)
      @arrivals = Booking.active.where(check_in: today..today + 7).includes(:house).order(:check_in)
      @departures_today = Booking.active.where(check_out: today).count
      @new_messages = ContactMessage.fresh.count
      @pending_reviews = Review.pending.count

      houses = House.count
      booked_nights = Booking.active.or(Booking.where(status: "Завершено"))
                             .where("check_in <= ? AND check_out > ?", month.last, month.first)
                             .sum { |b| ([b.check_out, month.last + 1].min - [b.check_in, month.first].max).to_i }
      @occupancy = houses.zero? ? 0 : (100.0 * booked_nights / (houses * month.count)).round
      @income = Payment.where(paid_on: month).sum(:amount)
      @by_source = Booking.where.not(status: "Скасовано").where(check_in: month).group(:source).count
    end
  end
end
