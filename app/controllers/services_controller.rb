# Власний код: каталог додаткових послуг садиби (FR-3)
class ServicesController < ApplicationController
  def index
    @services = Service.active.ordered
  end
end
