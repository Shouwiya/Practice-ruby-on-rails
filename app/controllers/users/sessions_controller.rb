module Users
  class SessionsController < Devise::SessionsController
    rate_limit to: 10, within: 3.minutes, only: :create, prepend: true,
      store: Rails.application.config.x.authentication_rate_limit_store,
      with: -> { redirect_to new_user_session_path, alert: "Too many attempts. Try again in a few minutes." }

    def create
      self.resource = warden.authenticate!(auth_options)
      if params[:admin_portal] == "true" && !resource.admin?
        sign_out(resource_name)
        return redirect_to admin_login_path, alert: "We couldn't sign you in with those details."
      end

      session[:authenticated_at] = Time.current.to_i
      super
    end

    def destroy
      session.delete(:authenticated_at)
      super
    end
  end
end
