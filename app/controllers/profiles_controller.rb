class ProfilesController < ApplicationController
  skip_before_action :authenticate_user!, only: :show

  def show
    @user = User.find_by!(username: params[:username])
    @posts = @user.posts.visible.for_feed.recent.limit(24)
  end

  def edit
    @user = current_user
  end

  def update
    @user = current_user
    if @user.update(params.expect(user: [:display_name, :bio]))
      redirect_to profile_path(@user.username), notice: "Profile updated."
    else
      render :edit, status: :unprocessable_content
    end
  end
end

