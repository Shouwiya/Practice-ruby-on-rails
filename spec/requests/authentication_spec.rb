require "rails_helper"
require_relative "../support/accounts"

RSpec.describe "Devise authentication", type: :request do
  include Accounts
  include ActiveSupport::Testing::TimeHelpers

  let(:password) { SecureRandom.hex(20) }
  let!(:member) { User.create!(username: "member", display_name: "Member", email: "member@example.test", password: password) }

  def login(overrides = {})
    post user_session_path, params: { user: { email: member.email, password: password }.merge(overrides) }
  end

  it "uses clean authentication paths" do
    expect(new_user_session_path).to eq("/sign_in")
    expect(user_session_path).to eq("/sign_in")
    expect(new_user_registration_path).to eq("/sign_up")
    expect(user_registration_path).to eq("/sign_up")
    expect(destroy_user_session_path).to eq("/sign_out")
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
    expect(response).to redirect_to(new_user_session_path)
  end

  it "redirects to the protected destination after signing in" do
    get edit_profile_path
    expect(response).to redirect_to(new_user_session_path)
    login
    expect(response).to redirect_to(edit_profile_path)
  end

  it "redirects signed-in users away from sign in and signup" do
    login
    [new_user_session_path, new_user_registration_path].each do |path|
      get path
      expect(response).to redirect_to(root_path)
    end
  end

  it "signs out and blocks later protected requests" do
    login
    delete destroy_user_session_path
    expect(response).to redirect_to(root_path)
    get edit_profile_path
    expect(response).to redirect_to(new_user_session_path)
  end

  it "redirects admins to moderation after login" do
    member.update!(role: :admin)
    login
    expect(response).to redirect_to(admin_root_path)
  end

  it "does not authenticate a member through the admin portal" do
    post user_session_path, params: { admin_portal: "true", user: { email: member.email, password: password } }
    expect(response).to redirect_to(admin_login_path)
    get new_post_path
    expect(response).to redirect_to(new_user_session_path)
  end

  it "blocks the eleventh login per IP and permits another attempt after the window" do
    10.times { login(password: SecureRandom.hex(20)) }
    login
    expect(response).to redirect_to(new_user_session_path)
    get new_post_path
    expect(response).to redirect_to(new_user_session_path)
    travel 181.seconds do
      login
      expect(response).to redirect_to(new_post_path)
    end
  end

  it "blocks the eleventh signup per IP without creating an account" do
    10.times { post user_registration_path, params: { user: { email: "invalid" } } }
    expect {
      post user_registration_path, params: { user: { username: "newuser", display_name: "New", email: "new@example.test", password: password, password_confirmation: password } }
    }.not_to change(User, :count)
    expect(response).to redirect_to(new_user_registration_path)
  end

  it "keeps login and signup budgets separate" do
    10.times { post user_registration_path, params: { user: { email: "invalid" } } }
    login
    expect(response).to redirect_to(root_path)
  end

  it "remembers only when requested, and clears remember-me on logout" do
    login(remember_me: "1")
    expect(cookies["remember_user_token"].present?).to be(true)
    delete destroy_user_session_path
    expect(cookies["remember_user_token"].present?).to be(false)
  end

  it "does not set a remember-me cookie by default" do
    login
    expect(cookies["remember_user_token"].present?).to be(false)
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
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  it "expires the ordinary login after fourteen days" do
    login
    travel 15.days do
      get new_post_path
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  it "does not expose Devise account deletion or bypass profile restrictions" do
    login
    expect { delete user_registration_path }.not_to change(User, :count)
    expect(response).to have_http_status(:not_found)
    patch user_registration_path, params: { user: { role: "admin" } }
    expect(response).to have_http_status(:not_found)
    expect(member.reload.member?).to be(true)
  end

  it "keeps password recovery unavailable until email delivery is configured" do
    post user_password_path, params: { user: { email: member.email } }
    expect(response).to have_http_status(:service_unavailable)
    expect(member.reload.reset_password_sent_at).to be_nil
  end

  it "resets a password through Devise in test without logging reset credentials" do
    config = Rails.application.config.x
    original_logger = ActionMailer::Base.logger
    original_enabled = config.password_reset_enabled
    config.password_reset_enabled = true
    ActionMailer::Base.logger = nil
    ActionMailer::Base.deliveries.clear
    # Test mail remains in memory; neither its body nor token is printed.
    token = member.send_reset_password_instructions
    expect(ActionMailer::Base.deliveries.size).to eq(1)
    replacement = SecureRandom.hex(20)
    patch user_password_path, params: { user: { reset_password_token: token, password: replacement, password_confirmation: replacement } }
    expect(response).to have_http_status(:redirect)
    expect(member.reload.valid_password?(replacement)).to be(true)
    expect(member.valid_password?(password)).to be(false)
    expect(member.reset_password_token.nil?).to be(true)
    delete destroy_user_session_path
    patch user_password_path, params: { user: { reset_password_token: token, password: password, password_confirmation: password } }
    expect(response).to have_http_status(:unprocessable_content)
    expect(member.reload.valid_password?(replacement)).to be(true)
  ensure
    config.password_reset_enabled = original_enabled
    ActionMailer::Base.logger = original_logger
    ActionMailer::Base.deliveries.clear
  end

  it "protects all social write actions from guests" do
    entry = member.posts.create!(title: "Morning", caption: "Light", topic: "Everyday")
    [post_comments_path(entry), post_like_path(entry), post_bookmark_path(entry), user_follow_path(member)].each do |path|
      post path
      expect(response).to redirect_to(new_user_session_path)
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
