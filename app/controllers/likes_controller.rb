class LikesController < ApplicationController
  def create
    post = Post.visible.find_by!(slug: params[:post_id])
    Current.user.likes.find_or_create_by!(post: post)
    redirect_back fallback_location: post_path(post), status: :see_other
  rescue ActiveRecord::RecordNotUnique
    redirect_back fallback_location: root_path, status: :see_other
  end

  def destroy
    post = Post.find_by!(slug: params[:post_id])
    Current.user.likes.where(post_id: post.id).destroy_all
    redirect_back fallback_location: root_path, status: :see_other
  end
end

