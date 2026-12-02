# Власний код: спільні налаштування й допоміжні методи для автоматизованих тестів (Minitest)
ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module TestData
  def create_house(attrs = {})
    House.create!({ name: "Будинок #{SecureRandom.hex(3)}", short: "Тестовий будинок", capacity: 6, bedrooms: 2,
                    price_per_night: 2000 }.merge(attrs))
  end

  def create_service(attrs = {})
    Service.create!({ name: "Послуга #{SecureRandom.hex(3)}", price: 500, unit: "за раз" }.merge(attrs))
  end

  def create_user(attrs = {})
    User.create!({ name: "Тест Користувач", email: "user#{SecureRandom.hex(4)}@example.com", phone: "+380501112233",
                   password: "Secret12345", role: "customer" }.merge(attrs))
  end

  # Бронювання на майбутні дати; source "Телефон", щоб тести не залежали від перевірки минулих дат
  def create_booking(attrs = {})
    house = attrs.delete(:house) || create_house
    from = attrs.delete(:from) || Date.current + 10
    nights = attrs.delete(:nights) || 2
    Booking.create!({ house: house, check_in: from, check_out: from + nights, guests: 2, guest_name: "Олег Тест",
                      phone: "+380671234567", source: "Телефон" }.merge(attrs))
  end
end

module ActiveSupport
  class TestCase
    include TestData
  end
end

class ActionDispatch::IntegrationTest
  include TestData

  # Застосунок пропускає лише сучасні браузери (allow_browser), тому тести представляються як Chrome
  BROWSER = { "User-Agent" => "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) " \
                              "Chrome/130.0 Safari/537.36" }.freeze

  %i[get post patch delete].each do |verb|
    define_method(verb) do |path, **args|
      super(path, **args, headers: BROWSER.merge(args[:headers] || {}))
    end
  end

  def sign_in(user, password: "Secret12345")
    post login_path, params: { email: user.email, password: password }
  end
end
