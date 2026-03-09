class PagesController < ApplicationController
  def training
    @page = Page.find_by(slug: 'training', published: true)
    @tariffs = Tariff.where(city: current_city).order(sort_order: :asc)
    @equipment_photos = EquipmentPhoto.where(published: true).with_attached_image.order(sort_order: :asc, id: :asc)
    @audience_items = AudienceItem.where(published: true).order(sort_order: :asc, id: :asc)
    @certificates = Certificate.where(published: true).with_attached_image.order(sort_order: :asc, id: :asc)
  end
end
