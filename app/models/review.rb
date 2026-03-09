class Review < ApplicationRecord
  has_one_attached :photo

  before_validation :generate_slug, on: :create
  validates :slug, uniqueness: true, presence: true
  validates :body, presence: true
  validates :photo, presence: true

  def self.ransackable_attributes(auth_object = nil)
    ["id", "author", "body", "published", "sort_order", "created_at", "updated_at", "slug"]
  end

  def self.ransackable_associations(auth_object = nil)
    ["photo_attachment", "photo_blob"]
  end

  private

  def generate_slug
    return if slug.present? || author.blank?
    # Ensure transliterations are available or use a basic parameterize
    self.slug = "#{author}-#{SecureRandom.hex(4)}".parameterize
  end
end
