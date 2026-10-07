# Fieldnotes: Rails authentication you can trace

Fieldnotes now uses Rails 8's generated authentication pattern, adapted to the
existing app. Devise is no longer a project dependency. No generator was run
over existing models: its Authentication/Current/Session pattern was integrated
without replacing existing data or social features.

## Open these files in order

1. config/routes.rb: GET /sign_in selects SessionsController#new.
2. app/views/sessions/new.html.erb: the form submits user[email] and
   user[password] to POST /sign_in (session_path).
3. app/controllers/sessions_controller.rb: rate_limit runs before login;
   User.authenticate_by checks the supplied credentials.
4. app/models/user.rb: has_secure_password uses bcrypt and password_digest.
   It verifies a password without decrypting a stored password.
5. app/controllers/concerns/authentication.rb: start_new_session_for resets
   the Rails session and creates a database Session belonging to the user.
   It sends the signed fieldnotes_session_id cookie with HttpOnly/SameSite=Lax
   and Secure in production. The cookie contains a signed session identifier,
   never the password.
6. app/models/session.rb: belongs_to :user connects sessions.user_id to users.id.
7. On the next request, resume_session verifies the cookie and looks up an
   unexpired Session. app/models/current.rb holds that session for the current
   request and delegates user to it. Current.user is the logged-in User object.
8. app/controllers/application_controller.rb includes Authentication.
   require_authentication redirects guests; allow_unauthenticated_access marks
   public actions. Public pages still restore the session to show owner controls.
9. DELETE /sign_out reaches SessionsController#destroy: destroy the session row,
   clear Current, reset the Rails session, and expire the authentication cookie.

## Authentication versus authorization

Authentication identifies the user. Authorization decides what they can do.
PostsController uses Current.user.posts.find_by!(slug: params[:id]) for editing,
updating and deleting. Admin::DashboardController checks Current.user.admin?.
Signup permits email, username, display_name and passwords, never role or user_id.
A hidden button is not an authorization check.

## Clean routes

GET /sign_in -> sessions#new
POST /sign_in -> sessions#create
DELETE /sign_out -> sessions#destroy
GET /sign_up -> registrations#new
POST /sign_up -> registrations#create
GET /admin/login -> sessions#new with admin_portal=true

New helpers: new_session_path, session_path, destroy_session_path,
new_registration_path, registration_path. Account deletion routes do not exist.

## What differs from the stock generator

The existing email column remains email (the stock example uses email_address).
Signup and admin checks are app features, not generated signup functionality.
Login and signup each allow 10 attempts per IP per 3 minutes with separate
MemoryStore budgets. This is per process; multi-process deployment needs a
shared rate-limit store. All sessions expire server-side after 14 days.
Remember me makes the signed cookie persistent for up to 14 days; otherwise it
is a browser-session cookie. Logout revokes the database session.
The new cookie name intentionally ignores old Devise/pre-Devise logins.

## Password preservation and migration

20261006190000_restore_rails_password_digest.rb reversibly renames
users.encrypted_password to password_digest. It changes no password values.
Before modifying development data, a disposable TEST user was created by
Devise; its SAME password was accepted by has_secure_password after the actual
migration, an incorrect password was rejected, and the reverse migration was
verified. Credentials were not printed/exported. The test transaction rolled back.
Development migration checks confirmed all user identities/profile data, all
social/session/attachment table counts, and foreign-key integrity were preserved.
The existing email column, user IDs and roles are unchanged.
Old nullable Devise recovery/remember columns remain unused to avoid needless
destructive schema changes. Historical migrations retain their historical names.
Rolling back this migration requires switching to matching Devise application code.

## Recovery and local limits

PasswordsController and PasswordsMailer follow the Rails token-reset pattern.
Recovery routes return 503 until config.x.password_reset_enabled is deliberately
enabled after configuring real email delivery. No reset link is advertised yet.
Successful reset invalidates the token and destroys the user's sessions.
Tests use in-memory mail only; no actual recovery email was sent.

## Verification

bundle exec rspec
ruby bin/rails zeitwerk:check

The suite checks login/logout, signup, admin restrictions, rate limits,
remember-me/expiry, cookie tampering, database revocation, password reset,
reversible password-column compatibility, and existing social behavior.
This implementation is complete; understanding it is a separate learning gate.
