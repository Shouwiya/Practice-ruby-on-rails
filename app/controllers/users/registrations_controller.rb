module Users
  class RegistrationsController < Devise::RegistrationsController
    rate_limit to: 10, within: 3.minutes, only: :create, prepend: true,
      store: Rails.application.config.x.authentication_rate_limit_store,
      with: -> { redirect_to new_user_registration_path, alert: "Please wait a few minutes before trying again." }

    # Profile editing remains in ProfilesController. Account deletion is not
    # part of this migration, even though registerable supplies those routes.
    prepend_before_action :disable_account_management, only: %i[edit update destroy cancel]

    protected

    def after_sign_up_path_for(_user)
      session[:authenticated_at] = Time.current.to_i
      root_path
    end

    def disable_account_management
      head :not_found
    end
  end
end
