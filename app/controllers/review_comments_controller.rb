class ReviewCommentsController < ApplicationController
  # All actions require a logged-in user, which the Authentication concern
  # enforces by default

  before_action :set_review
  before_action :set_own_review_comment, only: [ :edit, :update, :destroy ]

  def create
    @review_comment = @review.review_comments.build(review_comment_params.merge(user: Current.user))

    if @review_comment.save
      redirect_to review_path(@review, anchor: "comment-#{@review_comment.id}")
    else
      @review_comments = @review.review_comments.includes(:user).order(:created_at)
      render "reviews/show", status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @review_comment.update(review_comment_params)
      redirect_to review_path(@review, anchor: "comment-#{@review_comment.id}")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @review_comment.destroy
    redirect_to review_path(@review, anchor: "comments"), status: :see_other
  end

  private

  def set_review
    @review = Review.find(params[:review_id])
  end

  # Scoping the lookup to the current user means trying to change someone
  # else's comment results in a 404
  def set_own_review_comment
    @review_comment = @review.review_comments.where(user: Current.user).find(params[:id])
  end

  def review_comment_params
    params.expect(review_comment: [ :body ])
  end
end
