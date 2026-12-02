# Власний код: особистий кабінет — бронювання, звернення з відповідями, відгуки (FR-1, FR-5, FR-6)
class AccountController < ApplicationController
  before_action :require_login

  def show
    @bookings = current_user.bookings.includes(:house, :payments, :review).order(check_in: :desc)
    @messages = current_user.contact_messages.newest_first
  end
end
