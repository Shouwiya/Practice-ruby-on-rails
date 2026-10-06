# Fieldnotes authentication — Phase 1

Devise 5.0.4 now handles authentication. The existing page styling is retained.
Drafts, the login redesign, slideshow and JavaScript enhancements are not part of this change.

## Follow a request

1. `app/views/users/sessions/new.html.erb` submits `user[email]` and `user[password]` to `POST /sign_in`.
2. `Users::SessionsController` checks the rate limit BEFORE authentication callbacks.
3. Devise/Warden verifies the password against the User's bcrypt hash.
4. Rails retains authentication in its protected session cookie. No plaintext password is stored there.
5. On another request, Devise/Warden restores the User from that session; `current_user` returns that object.
6. `authenticate_user!` redirects a guest to sign in. `current_user.posts` restricts edits to the owner's posts.

Authentication identifies someone. Authorization decides what that person may do.
Admin access still requires `current_user.admin?`. Hiding a button is not authorization.
Public signup permits username/display_name/email/password fields, never role.

## Routes

| Method | Path | Purpose |
|---|---|---|
| GET | /sign_in | Login form |
| POST | /sign_in | Authenticate |
| DELETE | /sign_out | Logout |
| GET | /sign_up | Signup form |
| POST | /sign_up | Create member account |
| GET | /admin/login | Same authentication, admin entry point |

These paths use `devise_for`, `path` and `path_names`, not duplicate login routes.
Devise also generates edit/update/delete/cancel registration routes. The custom
registrations controller explicitly returns 404 for these: profile edits remain
in ProfilesController and account deletion was not introduced.

Password routes: GET /password/new, GET /password/edit, POST /password,
PATCH/PUT /password. They return 503 until `config.x.password_reset_enabled`
is enabled AFTER a real mail sender/delivery service is configured. There is no
misleading forgot-password link. Recovery is verified with in-memory test mail.
Do not enable development mail logging/previews that expose reset tokens.

## Database and compatibility

`20261006090000_migrate_users_to_devise.rb` reversibly renames `email_address`
to `email` and `password_digest` to `encrypted_password`. It adds nullable
reset_password_token, reset_password_sent_at and remember_created_at, plus a
unique reset-token index. Rails also renames the unique email index.
Despite its name, encrypted_password stores a one-way bcrypt hash.

Before development migration, `script/verify_legacy_password.rb` created a
disposable TEST user using has_secure_password, ran the real migration, checked
Devise valid_password? with the SAME random password, rejected a different
password, checked identity/index preservation, and verified the reverse migration.
The test runs in a rollback transaction and logs no credentials. Re-run with:

    ruby bin/rails runner -e test script/verify_legacy_password.rb

Old migration files retain historical column names intentionally. Active code,
fixtures, specs, seeds and the current schema use email consistently.
User IDs and social foreign keys stay unchanged. Existing users sign in again.
The legacy sessions TABLE is retained but unused; no legacy session data was deleted.
Rolling the database back also requires the corresponding older application code.

## Security behavior

- Login and signup each allow 10 attempts per IP within 3 minutes, with separate budgets.
- Limits run first, even when submitted credentials are valid; the eleventh request is blocked.
- The dedicated MemoryStore works even if page caching is disabled. It is per process,
  like the old development setup: multi-process deployment needs a shared store.
- Regular logins expire after 14 days; optional remember-me lasts up to 14 days.
- Logout clears the remembered login. Signed-in users are redirected off login/signup.
- Owner-scoped lookups, admin role checks, self-follow and duplicate relationship
  protections remain server-side. Login errors do not identify registered emails.

## Replaced legacy code

After the replacement passed authentication/social specs and the full suite, removed:
SessionsController, RegistrationsController, PasswordsController, Authentication
concern, Current and Session models, PasswordsMailer and their old auth/mail views.
Custom Devise controllers live in app/controllers/users; auth views in app/views/users.

## Verification

    bundle exec rspec spec/requests/authentication_spec.rb spec/requests/social_spec.rb
    bundle exec rspec
    ruby bin/rails zeitwerk:check

RSpec covers valid/invalid login, signup, role escalation rejection, logout,
protected redirects, signed-in redirects, admin restrictions, rate limits,
remember-me, expiry, password recovery and existing social behavior.
