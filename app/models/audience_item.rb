class AudienceItem < ApplicationRecord
  before_validation :generate_slug, on: :create
  validates :slug, uniqueness: true, presence: true

  def self.ransackable_attributes(auth_object = nil)
    ["created_at", "description", "id", "published", "sort_order", "title", "updated_at"]
  end

  private

  def generate_slug
    return if slug.present? || title.blank?
    self.slug = title.to_slug.normalize(transliterations: :russian).to_s
  end
end
