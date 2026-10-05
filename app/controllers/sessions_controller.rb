class SessionsController < ApplicationController
  allow_unauthenticated_access only: %i[new create]
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { redirect_to new_session_path, alert: "Too many attempts. Try again in a few minutes." }

  def new
  end

  def create
    user = User.authenticate_by(params.permit(:email_address, :password))
    if user && (params[:admin_portal] != "true" || user.admin?)
      start_new_session_for user
      redirect_to(user.admin? ? admin_root_path : after_authentication_url)
    else
      redirect_to(params[:admin_portal] == "true" ? admin_login_path : new_session_path, alert: "We couldn't sign you in with those details.")
    end
  end

  def destroy
    terminate_session
    redirect_to root_path, notice: "Signed out.", status: :see_other
  end
end
