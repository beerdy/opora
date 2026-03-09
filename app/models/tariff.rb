require 'babosa'

class Tariff < ApplicationRecord
  before_validation :generate_slug, on: :create
  validates :slug, uniqueness: true, presence: true
  validates :city, presence: true, inclusion: { in: ['Липецк', 'Воронеж', 'Москва'] }

  validates :name, presence: true
  validates :price_cents, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  monetize :price_cents, allow_nil: true

  default_scope { order(sort_order: :asc) }

  def self.ransackable_attributes(auth_object = nil)
    ["city", "created_at", "description", "features", "id", "name", "price_cents", "sort_order", "updated_at"]
  end

  def self.ransackable_associations(auth_object = nil)
    []
  end

  private

  def generate_slug
    return if slug.present? || name.blank? || city.blank?
    self.slug = Babosa::Identifier.new("#{city} #{name}").normalize(transliterations: :russian).to_s
  end
end
