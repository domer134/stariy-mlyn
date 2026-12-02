# Власний код: реєстрація клієнта (UC-01, FR-001..FR-003)
class UsersController < ApplicationController
  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params.merge(role: "customer"))
    if @user.save
      reset_session
      session[:user_id] = @user.id
      redirect_to account_path, notice: "Обліковий запис створено. Вітаємо, #{@user.name}!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def user_params
    params.require(:user).permit(:name, :email, :phone, :password, :password_confirmation)
  end
end
