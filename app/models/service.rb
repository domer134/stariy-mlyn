# Власний код: додаткова послуга садиби (чан, лазня, сніданок, прокат) (FR-2, FR-4)
class Service < ApplicationRecord
  UNITS = ["за раз", "за годину", "на особу", "за добу"].freeze

  has_many :booking_services, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: true, length: { maximum: 80 }
  validates :price, numericality: { greater_than: 0 }
  validates :unit, inclusion: { in: UNITS }

  scope :ordered, -> { order(:position, :name) }
  scope :active, -> { where(active: true) }
end
