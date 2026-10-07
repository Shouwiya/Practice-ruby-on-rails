require "rails_helper"
require_relative "../support/accounts"

RSpec.describe "Additional request failure paths", type: :request do
  include Accounts
  include ActiveJob::TestHelper
  let(:member) { create_member(username: "branches") }

  it "renders edit errors and preserves an existing post when an update is invalid" do
    entry = member.posts.create!(title: "Keep me", caption: "Original")
    sign_in(member)
    patch post_path(entry), params: { post: { title: "" } }
    expect(response).to have_http_status(:unprocessable_content)
    expect(entry.reload.title).to eq("Keep me")
    expect(response.body).to include("Title can&#39;t be blank")
  end

  it "renders profile errors rather than saving invalid profile data" do
    sign_in(member)
    patch update_profile_path, params: { user: { display_name: "" } }
    expect(response).to have_http_status(:unprocessable_content)
    expect(member.reload.display_name).to eq("Branches")
  end

  it "returns not found for a missing profile and post" do
    get profile_path("no_such_member")
    expect(response).to have_http_status(:not_found)
    get post_path("no-such-post")
    expect(response).to have_http_status(:not_found)
  end

  context "when password email delivery is configured in test" do
    around do |example|
      config = Rails.application.config.x
      enabled = config.password_reset_enabled
      mail_logger = ActionMailer::Base.logger
      config.password_reset_enabled = true
      ActionMailer::Base.logger = nil
      ActionMailer::Base.deliveries.clear
      Rails.logger.silence { example.run }
    ensure
      config.password_reset_enabled = enabled
      ActionMailer::Base.logger = mail_logger
      ActionMailer::Base.deliveries.clear
    end

    it "renders the request and valid-token edit forms" do
      get new_password_path
      expect(response).to have_http_status(:ok)
      get edit_password_path(member.password_reset_token)
      expect(response).to have_http_status(:ok)
    end

    it "sends test mail through the create action and gives unknown addresses the same redirect" do
      perform_enqueued_jobs do
        post passwords_path, params: { email: member.email }
      end
      expect(response).to redirect_to(new_session_path)
      expect(ActionMailer::Base.deliveries.size).to eq(1)
      perform_enqueued_jobs do
        post passwords_path, params: { email: "missing@example.test" }
      end
      expect(response).to redirect_to(new_session_path)
      expect(ActionMailer::Base.deliveries.size).to eq(1)
    end

    it "rejects a bad token without changing the password" do
      patch password_path("invalid-token"), params: { password: SecureRandom.hex(20) }
      expect(response).to redirect_to(new_password_path)
    end

    it "renders errors for mismatched replacement passwords" do
      patch password_path(member.password_reset_token), params: {
        password: SecureRandom.hex(20), password_confirmation: SecureRandom.hex(20)
      }
      expect(response).to have_http_status(:unprocessable_content)
    end
  end
end
