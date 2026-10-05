class BookmarksController < ApplicationController
  def create
    post = Post.visible.find_by!(slug: params[:post_id])
    Current.user.bookmarks.find_or_create_by!(post: post)
    redirect_back fallback_location: post_path(post), notice: "Saved to your collection.", status: :see_other
  rescue ActiveRecord::RecordNotUnique
    redirect_back fallback_location: root_path, status: :see_other
  end

  def destroy
    post = Post.find_by!(slug: params[:post_id])
    Current.user.bookmarks.where(post_id: post.id).destroy_all
    redirect_back fallback_location: root_path, notice: "Removed from saved.", status: :see_other
  end
end

