Devise.setup do |config|
  require "devise/orm/active_record"
  config.mailer_sender = "Fieldnotes <no-reply@example.test>"
  config.case_insensitive_keys = [:email]
  config.strip_whitespace_keys = [:email]
  config.password_length = 12..72
  config.stretches = Rails.env.test? ? 1 : 12
  config.pepper = nil
  config.remember_for = 2.weeks
  config.extend_remember_period = false
  config.expire_all_remember_me_on_sign_out = true
  config.sign_out_via = :delete
  config.responder.error_status = :unprocessable_content
  config.responder.redirect_status = :see_other
  config.paranoid = true
end
