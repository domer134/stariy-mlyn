# Власний код: модерація відгуків гостей (FR-5)
module Admin
  class ReviewsController < BaseController
    def index
      @status = params[:status].presence_in(Review::STATUSES) || "На модерації"
      @reviews = Review.where(status: @status).includes(:user, :house).order(created_at: :desc)
      @counts = Review.group(:status).count
    end

    def update
      review = Review.find(params[:id])
      if review.update(status: params.require(:review)[:status])
        redirect_to admin_reviews_path, notice: "Відгук #{review.user.name}: #{review.status.downcase}"
      else
        redirect_to admin_reviews_path, alert: review.errors.full_messages.to_sentence
      end
    end
  end
end
