require 'babosa'

class Product < ApplicationRecord
  before_validation :generate_slug, on: :create
  validates :slug, uniqueness: true, presence: true
  validates :city, presence: true, inclusion: { in: ['Липецк', 'Воронеж', 'Москва'] }

  monetize :price_cents, allow_nil: true
  
  has_rich_text :description
  has_many_attached :images
  def self.ransackable_attributes(auth_object = nil)
    ["city", "created_at", "id", "model", "name", "price_cents", "published", "short_description", "sort_order", "updated_at"]
  end

  def self.ransackable_associations(auth_object = nil)
    ["rich_text_description", "images_attachments", "images_blobs"]
  end

  private

  def generate_slug
    return if slug.present? || name.blank? || city.blank?
    self.slug = Babosa::Identifier.new("#{city} #{name}").normalize(transliterations: :russian).to_s
  end
end

