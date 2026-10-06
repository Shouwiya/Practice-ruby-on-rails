class User < ApplicationRecord
  devise :database_authenticatable, :registerable, :recoverable, :rememberable, :validatable
  enum :role, { member: 0, admin: 1 }, default: :member
  has_many :posts, dependent: :destroy
  has_many :comments, dependent: :destroy
  has_many :likes, dependent: :destroy
  has_many :bookmarks, dependent: :destroy
  has_many :following_relationships, class_name: "Follow", foreign_key: :follower_id, dependent: :destroy
  has_many :follower_relationships, class_name: "Follow", foreign_key: :followed_id, dependent: :destroy
  has_many :following, through: :following_relationships, source: :followed
  has_many :followers, through: :follower_relationships, source: :follower

  normalizes :email, with: ->(value) { value.strip.downcase }
  normalizes :username, with: ->(value) { value.strip.downcase }
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :username, presence: true, uniqueness: true, length: { in: 3..24 }, format: { with: /\A[a-z0-9_]+\z/, message: "uses letters, numbers, and underscores only" }
  validates :display_name, presence: true, length: { maximum: 50 }
  validates :bio, length: { maximum: 240 }
  validates :password, length: { minimum: 12 }, allow_nil: true
end
