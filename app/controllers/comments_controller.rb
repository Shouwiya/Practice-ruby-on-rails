class CommentsController < ApplicationController
  def create
    @post = Post.visible.find_by!(slug: params[:post_id])
    @comment = @post.comments.new(params.expect(comment: [:body]))
    @comment.user = current_user
    if @comment.save
      redirect_to post_path(@post, anchor: "comments"), notice: "Comment added."
    else
      @comments = @post.comments.includes(:user).order(:created_at)
      render "posts/show", status: :unprocessable_content
    end
  end

  def destroy
    comment = current_user.comments.find(params[:id])
    post = comment.post
    comment.destroy!
    redirect_to post_path(post, anchor: "comments"), notice: "Comment deleted.", status: :see_other
  end
end

