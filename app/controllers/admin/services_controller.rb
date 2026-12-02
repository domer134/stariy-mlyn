# Власний код: наповнення каталогу додаткових послуг (FR-2)
module Admin
  class ServicesController < BaseController
    before_action :load_service, only: [:edit, :update]

    def index
      @services = Service.ordered
    end

    def new
      @service = Service.new(unit: "за раз", active: true)
    end

    def create
      @service = Service.new(service_params)
      if @service.save
        redirect_to admin_services_path, notice: "Послугу «#{@service.name}» додано"
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

    def update
      if @service.update(service_params)
        redirect_to admin_services_path, notice: "Послугу «#{@service.name}» збережено"
      else
        render :edit, status: :unprocessable_entity
      end
    end

    private

    def load_service
      @service = Service.find(params[:id])
    end

    def service_params
      params.require(:service).permit(:name, :description, :price, :unit, :position, :active)
    end
  end
end
