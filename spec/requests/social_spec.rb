require "rails_helper"
require_relative "../support/accounts"

RSpec.describe "Fieldnotes", type: :request do
  include Accounts
  include ActiveSupport::Testing::TimeHelpers
  after { travel_back }
  let!(:author) { create_member(username: "author") }
  let!(:entry) { author.posts.create!(title: "A quiet morning", caption: "A little light by the window.", topic: "Everyday") }

  it "renders the public feed, profile, detail and sign-in pages" do
    [root_path, profile_path(author.username), post_path(entry), new_user_session_path, new_user_registration_path, admin_login_path].each do |path|
      get path
      expect(response).to have_http_status(:ok), "Failed to render #{path}: #{response.status}"
    end
  end

  it "redirects guests to sign in before writing" do
    expect { post posts_path, params: { post: { title: "Test", caption: "Test" } } }.not_to change(Post, :count)
    expect(response).to redirect_to(new_user_session_path)
  end

  it "uses slugs in rendered links and redirects old numeric links" do
    get root_path
    expect(response.body).to include("/posts/#{entry.slug}")
    get "/posts/#{entry.id}"
    expect(response).to have_http_status(:moved_permanently)
    expect(response).to redirect_to(post_path(entry))
    follow_redirect!
    expect(response).to have_http_status(:ok)
  end

  it "creates a member even if signup submits an admin role" do
    password = SecureRandom.hex(20)
    expect {
      post new_user_registration_path, params: { user: { username: "newperson", display_name: "New Person", email: "new@example.test", password: password, password_confirmation: password, role: "admin" } }
    }.to change(User, :count).by(1)
    expect(User.find_by!(username: "newperson").role).to eq("member")
    expect(response).to redirect_to(root_path)
  end

  it "shows form errors for invalid signup" do
    post new_user_registration_path, params: { user: { username: "!", display_name: "", email: "bad", password: SecureRandom.hex(20) } }
    expect(response).to have_http_status(:unprocessable_content)
    expect(response.body).to include("A couple of things to check")
  end

  it "allows an author to create, edit and delete their post" do
    sign_in(author)
    get new_post_path
    expect(response).to have_http_status(:ok)
    post posts_path, params: { post: { title: "Walk", caption: "An afternoon walk", user_id: 999, hidden: true } }
    created = author.posts.find_by!(title: "Walk")
    expect(created.hidden).to be(false)
    get edit_post_path(created)
    expect(response).to have_http_status(:ok)
    patch post_path(created), params: { post: { caption: "An evening walk" } }
    expect(created.reload.caption).to eq("An evening walk")
    expect { delete post_path(created) }.to change(Post, :count).by(-1)
  end

  it "prevents a different member from changing or deleting someone else's post" do
    sign_in(create_member(username: "other"))
    patch post_path(entry), params: { post: { title: "Stolen" } }
    expect(response).to have_http_status(:not_found)
    expect(entry.reload.title).to eq("A quiet morning")
    expect { delete post_path(entry) }.not_to change(Post, :count)
    expect(response).to have_http_status(:not_found)
  end

  it "shows validation errors instead of saving an empty post" do
    sign_in(author)
    post posts_path, params: { post: { title: "", caption: "" } }
    expect(response).to have_http_status(:unprocessable_content)
  end

  it "saves and serves an uploaded photograph" do
    sign_in(author)
    photo = Rack::Test::UploadedFile.new(Rails.root.join("public/demo/coffee.jpg"), "image/jpeg")
    post posts_path, params: { post: { title: "My photograph", caption: "Morning", photo: photo } }
    uploaded = author.posts.find_by!(title: "My photograph")
    expect(uploaded.photo).to be_attached
    get post_path(uploaded)
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("My photograph")
  end

  it "allows commenting and prevents deleting someone else's comment" do
    comment = entry.comments.create!(user: author, body: "Original")
    member = create_member(username: "reader")
    sign_in(member)
    expect { post post_comments_path(entry), params: { comment: { body: "Lovely light" } } }.to change(Comment, :count).by(1)
    expect { delete comment_path(comment) }.not_to change(Comment, :count)
    expect(response).to have_http_status(:not_found)
    own = member.comments.last
    expect { delete comment_path(own) }.to change(Comment, :count).by(-1)
  end

  it "renders validation feedback for an empty comment" do
    sign_in(author)
    post post_comments_path(entry), params: { comment: { body: "" } }
    expect(response).to have_http_status(:unprocessable_content)
  end

  it "likes idempotently, unlikes, saves and unsaves" do
    sign_in(author)
    2.times { post post_like_path(entry) }
    expect(entry.likes.count).to eq(1)
    delete post_like_path(entry)
    expect(entry.likes.count).to eq(0)
    post post_bookmark_path(entry)
    get root_path(tab: "saved")
    expect(response.body).to include("A quiet morning")
    delete post_bookmark_path(entry)
    expect(author.bookmarks.count).to eq(0)
  end

  it "follows people and shows their posts in Following" do
    reader = create_member(username: "reader")
    sign_in(reader)
    post user_follow_path(author)
    get root_path(tab: "following")
    expect(response.body).to include("A quiet morning")
    delete user_follow_path(author)
    expect(reader.following.count).to eq(0)
  end

  it "searches and filters the public feed" do
    get root_path(q: "quiet", topic: "Everyday")
    expect(response.body).to include("A quiet morning")
    get root_path(q: "no-such-title")
    expect(response.body).not_to include("A quiet morning")
  end

  it "edits profiles but ignores role escalation" do
    sign_in(author)
    get edit_profile_path
    expect(response).to have_http_status(:ok)
    patch update_profile_path, params: { user: { bio: "I like photography.", role: "admin" } }
    expect(author.reload.bio).to eq("I like photography.")
    expect(author.role).to eq("member")
  end

  it "denies members both admin pages and moderation requests" do
    sign_in(author)
    get admin_root_path
    expect(response).to have_http_status(:forbidden)
    patch admin_moderate_post_path(entry), params: { hidden: "true" }
    expect(response).to have_http_status(:forbidden)
    expect(entry.reload.hidden).to be(false)
  end

  it "allows admins to hide and restore posts without deleting data" do
    sign_in(create_member(username: "moderator", role: :admin))
    get admin_root_path
    expect(response).to have_http_status(:ok)
    patch admin_moderate_post_path(entry), params: { hidden: "true" }
    expect(entry.reload.hidden).to be(true)
    get post_path(entry)
    expect(response).to have_http_status(:not_found)
    get root_path
    expect(response.body).not_to include("A quiet morning")
    patch admin_moderate_post_path(entry), params: { hidden: "false" }
    get post_path(entry)
    expect(response).to have_http_status(:ok)
  end

  it "rejects member login through the admin portal" do
    password = SecureRandom.hex(20)
    author.update!(password: password)
    post user_session_path, params: { user: { email: author.email, password: password }, admin_portal: "true" }
    expect(response).to redirect_to(admin_login_path)
  end

  it "logs out and blocks later authenticated actions" do
    sign_in(author)
    delete destroy_user_session_path
    get new_post_path
    expect(response).to redirect_to(new_user_session_path)
  end

  it "expires sessions after two weeks even if a browser retains the cookie" do
    sign_in(author)
    travel 15.days
    get new_post_path
    expect(response).to redirect_to(new_user_session_path)
  end
end
