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

  test "should list comments for anyone" do
    get review_path(@review)
    @review.review_comments.each do |comment|
      assert_select ".comment-body", text: comment.body
    end
  end

  test "should show the comment form when logged in" do
    sign_in_as users(:one)
    get review_path(@review)
    assert_select "form[action=?]", review_comments_path(@review)
  end

  test "should prompt to sign in instead of showing the form when logged out" do
    get review_path(@review)
    assert_select "form[action=?]", review_comments_path(@review), count: 0
    assert_select "a[href=?]", new_session_path, text: "Sign in"
  end

  test "should show edit and delete controls only on your own comments" do
    sign_in_as users(:one)
    get review_path(@review)

    own = review_comments(:two)
    other = review_comments(:one)
    assert_select "#comment-#{own.id} a[href=?]", edit_review_comment_path(@review, own)
    assert_select "#comment-#{own.id} form[action=?]", review_comment_path(@review, own)
    assert_select "#comment-#{other.id} a[href=?]", edit_review_comment_path(@review, other), count: 0
    assert_select "#comment-#{other.id} form[action=?]", review_comment_path(@review, other), count: 0
  end

  test "should not show edit or delete controls when logged out" do
    get review_path(@review)
    assert_select ".comment a", text: "Edit", count: 0
    assert_select ".comment form", count: 0
  end
end
