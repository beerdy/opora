class Product < ApplicationRecord
  has_rich_text :description
  has_many_attached :images
  def self.ransackable_attributes(auth_object = nil)
    ["created_at", "id", "model", "name", "price_cents", "published", "short_description", "sort_order", "updated_at"]
  end

  def self.ransackable_associations(auth_object = nil)
    ["rich_text_description", "images_attachments", "images_blobs"]
  end
end

