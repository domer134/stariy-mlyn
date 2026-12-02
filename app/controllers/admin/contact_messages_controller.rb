# Власний код: звернення відвідувачів — перегляд, відповідь, закриття (FR-6)
module Admin
  class ContactMessagesController < BaseController
    before_action :load_message, only: [:show, :update]

    def index
      @status = params[:status].presence_in(ContactMessage::STATUSES)
      scope = ContactMessage.newest_first
      @messages = @status ? scope.where(status: @status) : scope
      @counts = ContactMessage.group(:status).count
    end

    def show
    end

    def update
      ok = if params[:close]
        @message.update(status: "Закрито")
      else
        @message.answer!(params.require(:contact_message)[:reply].to_s.strip, by: current_user)
      end
      if ok
        redirect_to admin_contact_message_path(@message), notice: "Звернення оновлено"
      else
        render :show, status: :unprocessable_entity
      end
    end

    private

    def load_message
      @message = ContactMessage.find(params[:id])
    end
  end
end
