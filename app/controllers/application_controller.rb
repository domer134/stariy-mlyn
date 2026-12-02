# Файл згенеровано `rails new`; методи нижче написано власноруч
class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  helper_method :current_user, :logged_in?, :staff?, :admin?

  private

  def current_user
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def logged_in?
    current_user.present?
  end

  # Персонал садиби: менеджер або адміністратор (FR-1)
  def staff?
    logged_in? && current_user.staff?
  end

  def admin?
    logged_in? && current_user.admin?
  end

  def require_login
    return if logged_in?
    redirect_to login_path(back: request.fullpath), alert: "Спочатку увійдіть у систему"
  end

  # Кількості обраних послуг із форми бронювання: дозволені лише id наявних послуг
  def service_quantities
    params.fetch(:services, {}).permit(*Service.active.ids.map(&:to_s)).to_h
  end

  # Гість без облікового запису бачить лише бронювання, створені в його сесії
  def remember_booking(booking)
    (session[:booking_ids] ||= []) << booking.id
  end

  def booking_visible?(booking)
    Array(session[:booking_ids]).include?(booking.id) ||
      (logged_in? && (booking.user_id == current_user.id || staff?))
  end
end
