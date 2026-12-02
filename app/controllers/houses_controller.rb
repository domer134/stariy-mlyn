# Власний код: каталог будинків — пошук вільних дат, фільтри, сторінка будинку, експорт iCal (FR-3)
class HousesController < ApplicationController
  SORTS = { "position" => [:position, :name], "price_asc" => { price_per_night: :asc },
            "price_desc" => { price_per_night: :desc }, "capacity" => { capacity: :desc } }.freeze

  def index
    @guests = params[:guests].to_i.clamp(1, 20)
    @max_price = params[:max_price].to_i if params[:max_price].to_i.positive?
    @sort = params[:sort].presence_in(SORTS.keys) || "position"

    scope = House.published.with_attached_photos.for_guests(@guests)
    scope = scope.max_price(@max_price) if @max_price
    @houses = scope.order(SORTS[@sort])

    @check_in = parse_date(params[:check_in])
    @check_out = parse_date(params[:check_out])
    if @check_in && @check_out && @check_out > @check_in
      @nights = (@check_out - @check_in).to_i
      @free, @busy = @houses.partition { |h| h.available?(@check_in, @check_out) }
    elsif params[:check_in].present? || params[:check_out].present?
      flash.now[:alert] = "Вкажіть коректні дати: виїзд має бути пізніше за заїзд"
    end
  end

  def show
    @house = House.published.find(params[:id])
    @month = parse_month(params[:month]) || Date.current.beginning_of_month
    @busy = @house.busy_dates(@month..@month.end_of_month)
    @services = Service.active.ordered
    @reviews = @house.published_reviews
    @booking = Booking.new(house: @house, guests: [params[:guests].to_i, 1].max,
                           check_in: parse_date(params[:check_in]), check_out: parse_date(params[:check_out]),
                           guest_name: current_user&.name, phone: current_user&.phone, email: current_user&.email)
  end

  # Календар зайнятих дат у форматі iCal для Booking.com; доступ лише за секретним токеном
  def calendar
    house = House.find(params[:id])
    return head(:not_found) unless ActiveSupport::SecurityUtils.secure_compare(params[:token].to_s, house.ical_token)

    lines = ["BEGIN:VCALENDAR", "VERSION:2.0", "PRODID:-//Stariy Mlyn//Booking//UK"]
    house.bookings.active.where("check_out >= ?", Date.current).order(:check_in).each do |b|
      lines += ["BEGIN:VEVENT", "UID:booking-#{b.id}@stariy-mlyn", "DTSTART;VALUE=DATE:#{b.check_in.strftime('%Y%m%d')}",
                "DTEND;VALUE=DATE:#{b.check_out.strftime('%Y%m%d')}", "SUMMARY:Зайнято", "END:VEVENT"]
    end
    lines << "END:VCALENDAR"
    send_data lines.join("\r\n") + "\r\n", type: "text/calendar; charset=utf-8", disposition: "inline"
  end

  private

  def parse_date(value)
    Date.iso8601(value.to_s)
  rescue ArgumentError
    nil
  end

  def parse_month(value)
    Date.strptime(value.to_s, "%Y-%m")
  rescue ArgumentError
    nil
  end
end
