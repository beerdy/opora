class Review < ApplicationRecord
  has_one_attached :photo

  validates :body, presence: true
  validates :photo, presence: true

  def self.ransackable_attributes(auth_object = nil)
    ["author", "body", "created_at", "id", "published", "sort_order", "updated_at"]
  end

  def self.ransackable_associations(auth_object = nil)
    ["photo_attachment", "photo_blob"]
  end
end
