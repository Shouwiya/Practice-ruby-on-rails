module Admin
  class DashboardController < ApplicationController
    before_action :require_admin

    def index
      @users = User.order(created_at: :desc).limit(50)
      @posts = Post.includes(:user).order(created_at: :desc).limit(50)
      @stats = { members: User.count, posts: Post.count, comments: Comment.count, hidden: Post.where(hidden: true).count }
    end

    def moderate
      post = Post.find_by!(slug: params[:id])
      post.update!(hidden: params[:hidden] == "true")
      redirect_to admin_root_path, notice: post.hidden? ? "Post hidden from public feeds." : "Post restored.", status: :see_other
    end

    private

    def require_admin
      render "admin/forbidden", status: :forbidden unless Current.user.admin?
    end
  end
end

