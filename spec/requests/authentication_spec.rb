require "rails_helper"
require_relative "../support/accounts"

RSpec.describe "Rails authentication", type: :request do
  include Accounts
  include ActiveSupport::Testing::TimeHelpers
  around(:each, :sensitive_request) { |example| Rails.logger.silence { example.run } }

  let(:password) { SecureRandom.hex(20) }
  let!(:member) { User.create!(username: "member", display_name: "Member", email: "member@example.test", password: password) }

  def login(overrides = {})
    post session_path, params: { user: { email: member.email, password: password }.merge(overrides) }
  end

  it "uses clean authentication paths" do
    expect(new_session_path).to eq("/sign_in")
    expect(session_path).to eq("/sign_in")
    expect(new_registration_path).to eq("/sign_up")
    expect(registration_path).to eq("/sign_up")
    expect(destroy_session_path).to eq("/sign_out")
  end

  it "signs in with valid credentials and permits a protected page" do
    login
    expect(response).to redirect_to(root_path)
    get new_post_path
    expect(response).to have_http_status(:ok)
  end

  it "rejects invalid credentials without authenticating" do
    login(password: SecureRandom.hex(20))
    expect(response).to have_http_status(:unprocessable_content)
    get new_post_path
    expect(response).to redirect_to(new_session_path)
  end

  it "redirects to the protected destination after signing in" do
    get edit_profile_path
    expect(response).to redirect_to(new_session_path)
    login
    expect(response).to redirect_to(edit_profile_path)
  end

  it "redirects signed-in users away from sign in and signup" do
    login
    [new_session_path, new_registration_path].each do |path|
      get path
      expect(response).to redirect_to(root_path)
    end
  end

  it "signs out and blocks later protected requests" do
    login
    delete destroy_session_path
    expect(response).to redirect_to(root_path)
    get edit_profile_path
    expect(response).to redirect_to(new_session_path)
  end

  it "redirects admins to moderation after login" do
    member.update!(role: :admin)
    login
    expect(response).to redirect_to(admin_root_path)
  end

  it "does not authenticate a member through the admin portal" do
    post session_path, params: { admin_portal: "true", user: { email: member.email, password: password } }
    expect(response).to redirect_to(admin_login_path)
    get new_post_path
    expect(response).to redirect_to(new_session_path)
  end

  it "blocks the eleventh login per IP and permits another attempt after the window" do
    10.times { login(password: SecureRandom.hex(20)) }
    login
    expect(response).to redirect_to(new_session_path)
    get new_post_path
    expect(response).to redirect_to(new_session_path)
    travel 181.seconds do
      login
      expect(response).to redirect_to(new_post_path)
    end
  end

  it "blocks the eleventh signup per IP without creating an account" do
    10.times { post registration_path, params: { user: { email: "invalid" } } }
    expect {
      post registration_path, params: { user: { username: "newuser", display_name: "New", email: "new@example.test", password: password, password_confirmation: password } }
    }.not_to change(User, :count)
    expect(response).to redirect_to(new_registration_path)
  end

  it "keeps login and signup budgets separate" do
    10.times { post registration_path, params: { user: { email: "invalid" } } }
    login
    expect(response).to redirect_to(root_path)
  end

  it "remembers only when requested, and clears remember-me on logout" do
    login(remember_me: "1")
    expect(cookies["fieldnotes_session_id"].present?).to be(true)
    delete destroy_session_path
    expect(cookies["fieldnotes_session_id"].present?).to be(false)
  end

  it "uses a browser-session cookie by default with HttpOnly and SameSite protection" do
    login
    header = Array(response.headers["Set-Cookie"]).find { |value| value.include?("fieldnotes_session_id=") }.to_s.downcase
    expect(header.include?("httponly")).to be(true)
    expect(header.include?("samesite=lax")).to be(true)
    expect(header.include?("expires=")).to be(false)
  end
  it "restores login from remember-me after the browser session is lost" do
    login(remember_me: "1")
    cookies.delete(Rails.application.config.session_options[:key])
    get edit_profile_path
    expect(response).to have_http_status(:ok)
  end

  it "does not restore an expired remembered login" do
    login(remember_me: "1")
    cookies.delete(Rails.application.config.session_options[:key])
    travel 15.days do
      get edit_profile_path
      expect(response).to redirect_to(new_session_path)
    end
  end

  it "expires the ordinary login after fourteen days" do
    login
    travel 15.days do
      get new_post_path
      expect(response).to redirect_to(new_session_path)
    end
  end

  it "does not expose account deletion or bypass profile restrictions" do
    login
    expect { delete registration_path }.not_to change(User, :count)
    expect(response).to have_http_status(:not_found)
    patch registration_path, params: { user: { role: "admin" } }
    expect(response).to have_http_status(:not_found)
    expect(member.reload.member?).to be(true)
  end

  it "keeps password recovery unavailable until email delivery is configured" do
    post passwords_path, params: { email: member.email }
    expect(response).to have_http_status(:service_unavailable)
    expect(ActionMailer::Base.deliveries).to be_empty
  end

  it "resets a password with a Rails token and revokes sessions without logging credentials", :sensitive_request do
    config = Rails.application.config.x
    original_logger = ActionMailer::Base.logger
    original_enabled = config.password_reset_enabled
    config.password_reset_enabled = true
    ActionMailer::Base.logger = nil
    ActionMailer::Base.deliveries.clear
    login
    token = member.password_reset_token
    PasswordsMailer.reset(member).deliver_now
    expect(ActionMailer::Base.deliveries.size).to eq(1)
    replacement = SecureRandom.hex(20)
    patch password_path(token), params: { password: replacement, password_confirmation: replacement }
    expect(response).to redirect_to(new_session_path)
    expect(!!member.reload.authenticate(replacement)).to be(true)
    expect(!!member.authenticate(password)).to be(false)
    expect(member.sessions.count).to eq(0)
    get edit_profile_path
    expect(response).to redirect_to(new_session_path)
    patch password_path(token), params: { password: password, password_confirmation: password }
    expect(response).to redirect_to(new_password_path)
    expect(!!member.reload.authenticate(replacement)).to be(true)
  ensure
    config.password_reset_enabled = original_enabled
    ActionMailer::Base.logger = original_logger
    ActionMailer::Base.deliveries.clear
  end
  it "protects all social write actions from guests" do
    entry = member.posts.create!(title: "Morning", caption: "Light", topic: "Everyday")
    [post_comments_path(entry), post_like_path(entry), post_bookmark_path(entry), user_follow_path(member)].each do |path|
      post path
      expect(response).to redirect_to(new_session_path)
    end
    expect(Comment.count + Like.count + Bookmark.count + Follow.count).to eq(0)
  end

  it "prevents self follows and duplicate follows and bookmarks" do
    other = create_member(username: "other")
    entry = other.posts.create!(title: "Morning", caption: "Light", topic: "Everyday")
    login
    expect { post user_follow_path(member) }.not_to change(Follow, :count)
    2.times { post user_follow_path(other) }
    expect(member.following.count).to eq(1)
    2.times { post post_bookmark_path(entry) }
    expect(member.bookmarks.count).to eq(1)
  end
end
