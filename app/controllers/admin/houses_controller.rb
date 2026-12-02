# Власний код: наповнення каталогу будинків — характеристики, ціни, фото (FR-2)
module Admin
  class HousesController < BaseController
    before_action :load_house, only: [:edit, :update, :remove_photo]

    def index
      @houses = House.ordered.with_attached_photos
    end

    def new
      @house = House.new(capacity: 4, bedrooms: 2, published: true, theme: "#2E5E4E")
    end

    def create
      @house = House.new(house_params)
      if @house.save
        redirect_to admin_houses_path, notice: "Будинок «#{@house.name}» додано"
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

    def update
      # Нові фото додаються до наявних, а не замінюють їх
      new_photos = params.dig(:house, :photos).to_a.compact_blank
      @house.photos.attach(new_photos) if new_photos.any?
      if @house.update(house_params.except(:photos))
        redirect_to admin_houses_path, notice: "Будинок «#{@house.name}» збережено"
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def remove_photo
      @house.photos.find(params[:photo_id]).purge
      redirect_to edit_admin_house_path(@house), notice: "Фото видалено"
    end

    private

    def load_house
      @house = House.find(params[:id])
    end

    def house_params
      params.require(:house).permit(:name, :short, :description, :capacity, :bedrooms, :area, :amenities,
                                    :price_per_night, :theme, :position, :published, photos: [])
    end
  end
end
