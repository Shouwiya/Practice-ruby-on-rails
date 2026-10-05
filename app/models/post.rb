class Post < ApplicationRecord
  TOPICS = %w[Everyday Travel Architecture Food Nature].freeze
  DEMO_IMAGES = %w[mountains coast street coffee].freeze

  belongs_to :user
  has_one_attached :photo
  has_many :comments, dependent: :destroy
  has_many :likes, dependent: :destroy
  has_many :bookmarks, dependent: :destroy

  scope :visible, -> { where(hidden: false) }
  scope :recent, -> { order(created_at: :desc, id: :desc) }
  scope :for_feed, -> { includes(:user, :likes, :bookmarks, :comments).with_attached_photo }

  validates :title, presence: true, length: { maximum: 100 }
  validates :caption, presence: true, length: { maximum: 2200 }
  validates :location, length: { maximum: 80 }
  validates :topic, inclusion: { in: TOPICS }
  validates :demo_image, inclusion: { in: DEMO_IMAGES }, allow_nil: true
  validate :acceptable_photo
  before_validation :assign_slug, on: :create
  validates :slug, presence: true, uniqueness: true
  attr_readonly :slug

  # Route helpers use this readable identifier; database associations still use id.
  def to_param
    slug
  end

  private

  def assign_slug
    return if slug.present?

    base = title.to_s.parameterize.presence || "post"
    self.slug = "#{base}-#{SecureRandom.hex(6)}"
  end

  def acceptable_photo
    return unless photo.attached?

    errors.add(:photo, "must be a JPEG, PNG, or WebP image") unless photo.content_type.in?(%w[image/jpeg image/png image/webp])
    errors.add(:photo, "must be smaller than 5 MB") if photo.byte_size > 5.megabytes
  end
end

