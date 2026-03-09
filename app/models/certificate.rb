class Certificate < ApplicationRecord
  has_one_attached :image

  before_validation :generate_slug, on: :create
  validates :slug, uniqueness: true, presence: true
  validates :image, presence: true

  def self.ransackable_attributes(auth_object = nil)
    ["title", "slug", "published", "sort_order", "created_at", "updated_at", "id"]
  end

  def self.ransackable_associations(auth_object = nil)
    ["image_attachment", "image_blob"]
  end

  private

  def generate_slug
    return if slug.present? || title.blank?
    self.slug = title.parameterize
  end
end
