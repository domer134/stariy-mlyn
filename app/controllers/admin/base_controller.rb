# Власний код: базовий контролер службової панелі, доступ лише для manager/admin (NFR-004)
module Admin
  class BaseController < ApplicationController
    before_action :require_staff
    layout "admin"

    private

    def require_staff
      return if staff?
      redirect_to login_path(back: request.fullpath), alert: "Розділ доступний лише персоналу садиби"
    end

    # Дії, доступні тільки адміністратору (менеджер їх не бачить)
    def require_admin
      return if admin?
      redirect_to admin_root_path, alert: "Цей розділ доступний лише адміністратору"
    end

    def month_param
      Date.strptime(params[:month].to_s, "%Y-%m")
    rescue ArgumentError
      Date.current.beginning_of_month
    end
  end
end
