require "rails_helper"
require_relative "../support/accounts"

RSpec.describe "Posts HTML and JSON", type: :request do
  include Accounts
  let(:author) { create_member(username: "format_author") }
  let!(:entry) { author.posts.create!(title: "Morning walk", caption: "Quiet streets", topic: "Everyday") }

  it "still renders HTML by default" do
    get post_path(entry)
    expect(response).to have_http_status(:ok)
    expect(response.media_type).to eq("text/html")
    expect(response.body).to include("Morning walk")
  end

  it "returns a public collection for the JSON extension" do
    get posts_path(format: :json)
    expect(response).to have_http_status(:ok)
    expect(response.media_type).to eq("application/json")
    data = response.parsed_body
    expect(data.fetch("posts").map { |post| post.fetch("slug") }).to eq([entry.slug])
    expect(data.fetch("page")).to eq(1)
    expect(data.fetch("has_more")).to be(false)
  end

  it "negotiates JSON from the Accept header and limits public fields" do
    get post_path(entry), headers: { "Accept" => "application/json" }
    expect(response.media_type).to eq("application/json")
    data = response.parsed_body.fetch("post")
    expect(data.keys).to match_array(%w[slug title caption location topic created_at updated_at author])
    expect(data.fetch("author")).to eq("username" => author.username, "display_name" => author.display_name)
    expect(data.fetch("caption")).to eq("Quiet streets")
  end

  it "excludes hidden posts from both collection and individual JSON responses" do
    entry.update!(hidden: true)
    get posts_path(format: :json)
    expect(response.parsed_body.fetch("posts")).to eq([])
    get post_path(entry, format: :json)
    expect(response).to have_http_status(:not_found)
  end

  it "keeps the JSON format when redirecting an old numeric post URL" do
    get "/posts/#{entry.id}.json"
    expect(response).to redirect_to(post_path(entry, format: :json))
    expect(response).to have_http_status(:moved_permanently)
    follow_redirect!
    expect(response.media_type).to eq("application/json")
  end

  it "applies the same search and topic filters to JSON" do
    get posts_path(format: :json), params: { q: "missing" }
    expect(response.parsed_body.fetch("posts")).to eq([])
    get posts_path(format: :json), params: { topic: "Nature" }
    expect(response.parsed_body.fetch("posts")).to eq([])
  end

  it "paginates JSON without repeating records" do
    8.times { |i| author.posts.create!(title: "Extra #{i}", caption: "Light") }
    get posts_path(format: :json)
    first_page = response.parsed_body.fetch("posts").map { |post| post.fetch("slug") }
    expect(first_page.size).to eq(8)
    expect(response.parsed_body.fetch("has_more")).to be(true)
    get posts_path(format: :json), params: { page: 2 }
    second_page = response.parsed_body.fetch("posts").map { |post| post.fetch("slug") }
    expect(second_page.size).to eq(1)
    expect(first_page & second_page).to be_empty
  end

  it "does not expose a saved collection to a guest" do
    get posts_path(format: :json), params: { tab: "saved" }
    expect(response).to redirect_to(new_session_path)
  end

  it "rejects an unsupported response format" do
    get posts_path(format: :xml)
    expect(response).to have_http_status(:not_acceptable)
  end
end
