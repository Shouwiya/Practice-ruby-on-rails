class PasswordsController < ApplicationController
  allow_unauthenticated_access
  before_action :require_email_delivery
  before_action :set_user_by_token, only: %i[edit update]
  rate_limit to: 10, within: 3.minutes, only: :create, prepend: true,
    store: Rails.application.config.x.authentication_rate_limit_store,
    with: -> { head :too_many_requests }

  def new
  end

  def create
    if user = User.find_by(email: params[:email])
      PasswordsMailer.reset(user).deliver_later
    end
    redirect_to new_session_path, notice: "Password reset instructions sent if the account exists."
  end

  def edit
  end

  def update
    if @user.update(params.permit(:password, :password_confirmation))
      @user.sessions.destroy_all
      redirect_to new_session_path, notice: "Password has been reset."
    else
      render :edit, status: :unprocessable_content
    end
  end

  private
    def require_email_delivery
      head :service_unavailable unless Rails.application.config.x.password_reset_enabled
    end

    def set_user_by_token
      @user = User.find_by_password_reset_token!(params[:token])
    rescue ActiveSupport::MessageVerifier::InvalidSignature
      redirect_to new_password_path, alert: "Password reset link is invalid or has expired."
    end
end
