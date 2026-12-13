class ReviewsController < ApplicationController
  # Authenticate the user if they're logged in with resume_session, but don't
  # require them to be logged in to view the page
  allow_unauthenticated_access
  before_action :resume_session

  def show
    @review = Review.includes(:user, :movie).find(params[:id])
    @review_comments = @review.review_comments.includes(:user).order(:created_at)
    @review_comment = ReviewComment.new
  end
end
