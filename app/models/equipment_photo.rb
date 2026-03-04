class EquipmentPhoto < ApplicationRecord
  before_validation :generate_slug, on: :create
  validates :slug, uniqueness: true, presence: true

  has_one_attached :image

  def self.ransackable_attributes(auth_object = nil)
    ["alt_text", "created_at", "id", "published", "sort_order", "updated_at"]
  end

  def self.ransackable_associations(auth_object = nil)
    ["image_attachment", "image_blob"]
  end

  private

  def generate_slug
    return if slug.present? || alt_text.blank?
    self.slug = alt_text.to_slug.normalize(transliterations: :russian).to_s
  end
end
