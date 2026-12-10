require "test_helper"

class ReviewsControllerTest < ActionDispatch::IntegrationTest
  def setup
    @review = reviews(:one)
  end

  test "should allow access without authentication" do
    get review_path(@review)
    assert_response :success
  end

  test "should allow access with authentication" do
    sign_in_as users(:one)
    get review_path(@review)
    assert_response :success
  end

  test "should display the review with its movie and author" do
    get review_path(@review)
    assert_select ".review-body", text: @review.body
    assert_select "a[href=?]", movie_path(@review.movie), text: @review.movie.title
    assert_select "a[href=?]", user_path(@review.user.username), text: @review.user.username
  end

  test "should return not found for a missing review" do
    get review_path(id: 0)
    assert_response :not_found
  end
end
