class SessionsController < ApplicationController
  allow_unauthenticated_access only: %i[new create]
  rate_limit to: 10, within: 3.minutes, only: :create, prepend: true,
    store: Rails.application.config.x.authentication_rate_limit_store,
    with: -> { redirect_to new_session_path, alert: "Too many attempts. Try again in a few minutes." }
  before_action :redirect_authenticated, only: %i[new create]

  def new
  end

  def create
    user = User.authenticate_by(params.expect(user: [:email, :password]))
    if user && (params[:admin_portal] != "true" || user.admin?)
      start_new_session_for(user, remember: params.dig(:user, :remember_me) == "1")
      destination = after_authentication_url
      redirect_to(user.admin? ? admin_root_path : destination, status: :see_other)
    elsif params[:admin_portal] == "true"
      redirect_to admin_login_path, alert: "We couldn't sign you in with those details."
    else
      flash.now[:alert] = "We couldn't sign you in with those details."
      render :new, status: :unprocessable_content
    end
  end

  def destroy
    terminate_session
    redirect_to root_path, notice: "Signed out.", status: :see_other
  end

  private
    def redirect_authenticated
      redirect_to root_path if authenticated?
    end
end
