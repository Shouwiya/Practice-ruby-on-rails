require "rails_helper"
require_relative "../support/accounts"

RSpec.describe "Rails session lifecycle", type: :request do
  include Accounts
  let!(:member) { create_member(username: "owner") }

  it "persists a session and restores the owner on a public detail page" do
    entry = member.posts.create!(title: "Morning", caption: "Light", topic: "Everyday")
    expect { sign_in(member) }.to change { member.sessions.count }.by(1)
    get post_path(entry)
    expect(response.body).to include(edit_post_path(entry))
    delete destroy_session_path
    expect(member.sessions.count).to eq(0)
    get post_path(entry)
    expect(response.body).not_to include(edit_post_path(entry))
  end

  it "rejects a cookie that is not signed by the application" do
    sign_in(member)
    cookies[:fieldnotes_session_id] = "not-a-valid-signature"
    get edit_profile_path
    expect(response).to redirect_to(new_session_path)
  end

  it "rejects a session revoked in the database even if the browser keeps its cookie" do
    sign_in(member)
    member.sessions.destroy_all
    get edit_profile_path
    expect(response).to redirect_to(new_session_path)
  end

  it "does not restore obsolete authentication cookies" do
    cookies[:session_id] = "obsolete-session"
    cookies[:remember_user_token] = "obsolete-remembered-login"
    get edit_profile_path
    expect(response).to redirect_to(new_session_path)
  end
end
