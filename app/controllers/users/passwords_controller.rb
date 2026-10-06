module Users
  class PasswordsController < Devise::PasswordsController
    prepend_before_action :require_email_delivery
    rate_limit to: 10, within: 3.minutes, only: :create, prepend: true,
      store: Rails.application.config.x.authentication_rate_limit_store,
      with: -> { head :too_many_requests }

    private

    def require_email_delivery
      head :service_unavailable unless Rails.application.config.x.password_reset_enabled
    end
  end
end
