# Власний код: форма зворотного зв'язку для будь-якого відвідувача (FR-6)
class ContactMessagesController < ApplicationController
  rate_limit to: 5, within: 10.minutes, only: :create,
             with: -> { redirect_to new_contact_message_path, alert: "Забагато звернень поспіль. Спробуйте пізніше." }

  def new
    @message = ContactMessage.new(name: current_user&.name, email: current_user&.email, phone: current_user&.phone,
                                  subject: params[:subject].presence_in(ContactMessage::SUBJECTS))
  end

  def create
    @message = ContactMessage.new(message_params.merge(user: current_user, status: "Нове"))
    if @message.save
      notice = "Звернення надіслано. Відповідь надійде на #{@message.email}"
      notice += " і з'явиться в особистому кабінеті" if logged_in?
      redirect_to root_path, notice: "#{notice}."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def message_params
    params.require(:contact_message).permit(:name, :email, :phone, :subject, :body)
  end
end
