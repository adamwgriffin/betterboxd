require "test_helper"

class ReviewCommentsControllerTest < ActionDispatch::IntegrationTest
  def setup
    @user = users(:one)
    @review = reviews(:one)
  end

  test "should create a comment when logged in" do
    sign_in_as @user

    assert_difference -> { @review.review_comments.count }, 1 do
      post review_comments_path(@review), params: { review_comment: { body: "Great review!" } }
    end

    comment = @review.review_comments.order(:created_at).last
    assert_equal @user, comment.user
    assert_redirected_to review_path(@review, anchor: "comment-#{comment.id}")
  end

  test "should not create a comment when not logged in" do
    assert_no_difference -> { ReviewComment.count } do
      post review_comments_path(@review), params: { review_comment: { body: "Great review!" } }
    end

    assert_redirected_to new_session_path
  end

  test "should re-render the review with errors when the comment is blank" do
    sign_in_as @user

    assert_no_difference -> { ReviewComment.count } do
      post review_comments_path(@review), params: { review_comment: { body: "   " } }
    end

    assert_response :unprocessable_entity
    assert_select ".review-body", text: @review.body
    assert_select "form", text: /can't be blank/
  end

  test "should show the edit form for your own comment" do
    sign_in_as @user
    comment = review_comments(:two)

    get edit_review_comment_path(@review, comment)

    assert_response :success
    assert_select "textarea", text: comment.body
  end

  test "should update your own comment" do
    sign_in_as @user
    comment = review_comments(:two)

    patch review_comment_path(@review, comment), params: { review_comment: { body: "Updated thoughts" } }

    assert_redirected_to review_path(@review, anchor: "comment-#{comment.id}")
    assert_equal "Updated thoughts", comment.reload.body
  end

  test "should re-render the edit form with errors when the update is blank" do
    sign_in_as @user
    comment = review_comments(:two)

    patch review_comment_path(@review, comment), params: { review_comment: { body: "   " } }

    assert_response :unprocessable_entity
    assert_select "form", text: /can't be blank/
    assert_equal "Thanks! I rewatch it every year.", comment.reload.body
  end

  test "should delete your own comment" do
    sign_in_as @user
    comment = review_comments(:two)

    assert_difference -> { ReviewComment.count }, -1 do
      delete review_comment_path(@review, comment)
    end

    assert_redirected_to review_path(@review, anchor: "comments")
  end

  test "should not allow editing, updating or deleting someone else's comment" do
    sign_in_as @user
    comment = review_comments(:one)

    get edit_review_comment_path(@review, comment)
    assert_response :not_found

    patch review_comment_path(@review, comment), params: { review_comment: { body: "Hijacked" } }
    assert_response :not_found
    assert_equal "Totally agree, the diner scene is perfect.", comment.reload.body

    assert_no_difference -> { ReviewComment.count } do
      delete review_comment_path(@review, comment)
    end
    assert_response :not_found
  end

  test "should require login to update or delete a comment" do
    comment = review_comments(:two)

    patch review_comment_path(@review, comment), params: { review_comment: { body: "Updated" } }
    assert_redirected_to new_session_path

    assert_no_difference -> { ReviewComment.count } do
      delete review_comment_path(@review, comment)
    end
    assert_redirected_to new_session_path
  end
end
