# Власний код: відгук гостя після завершеного проживання (FR-5)
class ReviewsController < ApplicationController
  before_action :require_login
  before_action :load_booking

  def new
    @review = Review.new(rating: 5)
  end

  def create
    @review = @booking.build_review(params.require(:review).permit(:rating, :body).merge(user: current_user))
    if @review.save
      redirect_to account_path, notice: "Дякуємо! Відгук з'явиться на сайті після перевірки менеджером."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def load_booking
    @booking = current_user.bookings.includes(:house).find_by(id: params[:booking_id])
    return if @booking&.reviewable_by?(current_user)
    redirect_to account_path, alert: "Відгук можна залишити лише один раз після завершеного проживання"
  end
end
