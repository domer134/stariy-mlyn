# Власний код: календар завантаження всіх будинків за місяць (FR-050)
module Admin
  class CalendarController < BaseController
    def index
      @month = month_param
      @days = (@month..@month.end_of_month).to_a
      @houses = House.ordered
      bookings = Booking.where.not(status: "Скасовано")
                        .where("check_in <= ? AND check_out > ?", @days.last, @days.first)
      # Для кожного будинку і дня — бронювання, яке займає цю ніч
      @cells = Hash.new { |h, k| h[k] = {} }
      bookings.each do |b|
        (b.check_in...b.check_out).each { |d| @cells[b.house_id][d] = b if d.in?(@days.first..@days.last) }
      end
    end
  end
end
