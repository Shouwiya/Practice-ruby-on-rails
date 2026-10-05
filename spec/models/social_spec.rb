require "rails_helper"
require_relative "../support/accounts"

RSpec.describe "Social models", type: :model do
  include Accounts

  it "normalizes usernames and stores new accounts as members" do
    user = User.new(username: "  Omar_Test ", display_name: "Omar", email_address: " OMAR@example.test ", password: SecureRandom.hex(20))
    expect(user).to be_valid
    expect(user.username).to eq("omar_test")
    expect(user.email_address).to eq("omar@example.test")
    expect(user.role).to eq("member")
  end

  it "requires a title and caption for a post" do
    post = create_member.posts.new
    expect(post).not_to be_valid
    expect(post.errors[:title]).to be_present
    expect(post.errors[:caption]).to be_present
  end

  it "prevents duplicate likes and bookmarks" do
    user = create_member
    post = user.posts.create!(title: "Morning", caption: "A quiet morning")
    Like.create!(user: user, post: post)
    Bookmark.create!(user: user, post: post)
    expect(Like.new(user: user, post: post)).not_to be_valid
    expect(Bookmark.new(user: user, post: post)).not_to be_valid
  end

  it "prevents following yourself" do
    user = create_member
    expect(Follow.new(follower: user, followed: user)).not_to be_valid
  end

  it "removes dependent interactions when an author deletes their post" do
    user = create_member
    post = user.posts.create!(title: "Morning", caption: "A quiet morning")
    Comment.create!(user: user, post: post, body: "Lovely")
    Like.create!(user: user, post: post)
    Bookmark.create!(user: user, post: post)
    expect { post.destroy! }.to change(Comment, :count).by(-1).and change(Like, :count).by(-1).and change(Bookmark, :count).by(-1)
  end

  it "rejects executable uploads" do
    post = create_member.posts.new(title: "Upload", caption: "A photograph")
    post.photo.attach(io: StringIO.new("<script>alert(1)</script>"), filename: "unsafe.html", content_type: "text/html")
    expect(post).not_to be_valid
    expect(post.errors[:photo]).to include("must be a JPEG, PNG, or WebP image")
  end

  it "requires nonblank comments" do
    user = create_member
    post = user.posts.create!(title: "Morning", caption: "A quiet morning")
    expect(Comment.new(user: user, post: post, body: " ")).not_to be_valid
  end

  it "creates distinct readable slugs for duplicate titles without changing foreign keys" do
    user = create_member
    first = user.posts.create!(title: "Morning Coffee!", caption: "First cup")
    second = user.posts.create!(title: "Morning Coffee!", caption: "Second cup")
    expect(first.slug).to match(/\Amorning-coffee-[a-f0-9]{12}\z/)
    expect(second.slug).not_to eq(first.slug)
    expect(first.to_param).to eq(first.slug)
    expect(first.user_id).to eq(user.id)
    expect(user.posts.find(first.id).id).to eq(first.id)
  end

  it "keeps shared links stable after editing a title" do
    post = create_member.posts.create!(title: "Morning", caption: "A quiet morning")
    original_slug = post.slug
    post.update!(title: "Evening")
    expect(post.reload.slug).to eq(original_slug)
  end

  it "provides a safe slug when a title has no URL-friendly letters" do
    post = create_member.posts.create!(title: "!!!", caption: "A moment")
    expect(post.slug).to match(/\Apost-[a-f0-9]{12}\z/)
  end
end
