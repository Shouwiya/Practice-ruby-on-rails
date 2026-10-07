class RegistrationsController < ApplicationController
  allow_unauthenticated_access only: %i[new create]
  rate_limit to: 10, within: 3.minutes, only: :create, prepend: true,
    store: Rails.application.config.x.authentication_rate_limit_store,
    with: -> { redirect_to new_registration_path, alert: "Please wait a few minutes before trying again." }
  before_action :redirect_authenticated

  def new
    @user = User.new
  end

  def create
    @user = User.new(params.expect(user: [:email, :username, :display_name, :password, :password_confirmation]))
    if @user.save
      start_new_session_for(@user)
      redirect_to root_path, notice: "Welcome to Fieldnotes, #{@user.display_name}.", status: :see_other
    else
      render :new, status: :unprocessable_content
    end
  end

  private
    def redirect_authenticated
      redirect_to root_path if authenticated?
    end
end
