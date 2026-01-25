class Page < ApplicationRecord
  has_rich_text :body
  has_one_attached :hero_image
  def self.ransackable_attributes(auth_object = nil)
    ["body", "created_at", "hero_image", "id", "meta_description", "meta_title", "published", "slug", "title", "updated_at"]
  end

  def self.ransackable_associations(auth_object = nil)
    ["rich_text_body"]
  end
end

