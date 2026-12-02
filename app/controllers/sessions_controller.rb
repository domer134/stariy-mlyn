# Власний код: вхід і вихід, блокування після 5 невдалих спроб (FR-1)
class SessionsController < ApplicationController
  # Додаткове обмеження частоти запитів з однієї адреси
  rate_limit to: 20, within: 3.minutes, only: :create,
             with: -> { redirect_to login_path, alert: "Забагато спроб входу. Спробуйте за кілька хвилин." }

  def new
  end

  def create
    user = User.find_by(email: params[:email].to_s.strip.downcase)

    if user&.locked?
      minutes = ((user.locked_until - Time.current) / 60).ceil
      flash.now[:alert] = "Обліковий запис тимчасово заблоковано після #{User::MAX_FAILED_ATTEMPTS} невдалих спроб. " \
                          "Спробуйте через #{minutes} хв."
      return render :new, status: :unprocessable_entity
    end

    if user&.authenticate(params[:password])
      user.reset_failed_logins!
      reset_session # нова сесія після входу захищає від фіксації сесії
      session[:user_id] = user.id
      back = params[:back].to_s
      back = nil unless back.start_with?("/") && !back.start_with?("//")
      redirect_to back || (user.staff? ? admin_root_path : account_path), notice: "Ви увійшли як #{user.name}"
    else
      user&.register_failed_login!
      flash.now[:alert] = "Невірний email або пароль"
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    reset_session
    redirect_to root_path, notice: "Ви вийшли з системи"
  end
end
