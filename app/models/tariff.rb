class Tariff < ApplicationRecord
  has_rich_text :description
  
  validates :name, presence: true
  validates :price_cents, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true

  default_scope { order(sort_order: :asc) }

  def self.ransackable_attributes(auth_object = nil)
    ["created_at", "description", "features", "id", "name", "price_cents", "sort_order", "updated_at"]
  end

  def self.ransackable_associations(auth_object = nil)
    ["rich_text_description"]
  end
end
