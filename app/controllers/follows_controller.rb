class FollowsController < ApplicationController
  def create
    user = User.find(params[:user_id])
    return redirect_to profile_path(user.username), alert: "You cannot follow yourself." if user == current_user
    current_user.following_relationships.find_or_create_by!(followed: user)
    redirect_to profile_path(user.username), notice: "Following #{user.display_name}.", status: :see_other
  rescue ActiveRecord::RecordNotUnique
    redirect_back fallback_location: root_path, status: :see_other
  end

  def destroy
    user = User.find(params[:user_id])
    current_user.following_relationships.where(followed: user).destroy_all
    redirect_to profile_path(user.username), notice: "Unfollowed.", status: :see_other
  end
end

