require "rails_helper"
require_relative "../support/accounts"

RSpec.describe Post, type: :model do
  include Accounts
  let(:author) { create_member(username: "day5_author") }
  let(:entry) { author.posts.build(title: "Morning coffee", caption: "A quiet start.") }

  context "with the required fields" do
    it "is valid with an owner, title, and caption" do
      expect(entry).to be_valid
    end
  end

  context "without a title" do
    it "rejects the post and reports the title error" do
      entry.title = ""
      expect(entry).not_to be_valid
      expect(entry.errors[:title]).to include("can't be blank")
    end
  end

  context "without a caption" do
    it "rejects the post and reports the caption error" do
      entry.caption = ""
      expect(entry).not_to be_valid
      expect(entry.errors[:caption]).to include("can't be blank")
    end
  end
end
