# Власний код: головна сторінка — пошук вільних дат, будинки й послуги (FR-3)
class HomeController < ApplicationController
  def index
    @houses = House.published.ordered.with_attached_photos
    @services = Service.active.ordered.limit(4)
    @check_in = Date.current + 7
    @check_out = @check_in + 2
  end
end
