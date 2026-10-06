class ApplicationController < ActionController::Base
  before_action :expire_old_login
  before_action :authenticate_user!, unless: :devise_controller?
  before_action :configure_signup_fields, if: :devise_controller?
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  protected

  def configure_signup_fields
    devise_parameter_sanitizer.permit(:sign_up, keys: [:username, :display_name])
  end

  def after_sign_in_path_for(user)
    user.admin? ? admin_root_path : (stored_location_for(user) || root_path)
  end

  def after_sign_out_path_for(_scope)
    root_path
  end

  def expire_old_login
    return unless user_signed_in?

    session[:authenticated_at] ||= Time.current.to_i
    if session[:authenticated_at] < 2.weeks.ago.to_i
      sign_out(:user)
      session.delete(:authenticated_at)
    end
  end
end
