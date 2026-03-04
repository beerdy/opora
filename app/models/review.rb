class Review < ApplicationRecord
  before_validation :generate_slug, on: :create
  validates :slug, uniqueness: true, presence: true

  has_one_attached :photo

  validates :body, presence: true
  validates :photo, presence: true

  def self.ransackable_attributes(auth_object = nil)
    ["author", "body", "created_at", "id", "published", "sort_order", "updated_at"]
  end

  def self.ransackable_associations(auth_object = nil)
    ["photo_attachment", "photo_blob"]
  end

  private

  def generate_slug
    return if slug.present? || author.blank?
    self.slug = "#{author}-#{SecureRandom.hex(4)}".to_slug.normalize(transliterations: :russian).to_s
  end
end
