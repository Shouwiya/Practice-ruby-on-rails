require "rails_helper"
require_relative "../support/accounts"

RSpec.describe "Day 5: post requests", type: :request do
  include Accounts
  let(:author) { create_member(username: "day5_author") }

  describe "GET /posts" do
    it "renders a saved post in the feed" do
      author.posts.create!(title: "My morning walk", caption: "A little fresh air.")
      get posts_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("My morning walk")
    end
  end

  describe "POST /posts" do
    context "when signed in" do
      before { sign_in(author) }

      it "saves a post owned by the signed-in user and redirects to its slug" do
        expect {
          post posts_path, params: { post: { title: "My evening walk", caption: "A quiet street." } }
        }.to change(Post, :count).by(1)

        created = author.posts.find_by!(title: "My evening walk")
        expect(created.user_id).to eq(author.id)
        expect(created.caption).to eq("A quiet street.")
        expect(response).to redirect_to(post_path(created))
      end

      it "does not save a post with a missing title and shows the form again" do
        expect {
          post posts_path, params: { post: { title: "", caption: "A quiet street." } }
        }.not_to change(Post, :count)

        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include("Title can&#39;t be blank")
      end
    end

    context "when signed out" do
      it "saves nothing and redirects to sign in" do
        expect {
          post posts_path, params: { post: { title: "My walk", caption: "Fresh air." } }
        }.not_to change(Post, :count)

        expect(response).to redirect_to(new_user_session_path)
      end
    end
  end
end
