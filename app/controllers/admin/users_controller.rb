# Власний код: користувачі та ролі, лише для адміністратора (FR-053)
module Admin
  class UsersController < BaseController
    before_action :require_admin

    def index
      @users = User.order(:role, :name)
    end

    def update
      user = User.find(params[:id])
      if user == current_user
        redirect_to admin_users_path, alert: "Свою роль змінити не можна"
      elsif user.update(role: params.require(:user)[:role])
        redirect_to admin_users_path, notice: "Роль користувача #{user.name}: #{user.role_name}"
      else
        redirect_to admin_users_path, alert: user.errors.full_messages.to_sentence
      end
    end
  end
end
