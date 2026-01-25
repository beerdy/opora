class PagesController < ApplicationController
  def training
    @page = Page.find_by(slug: 'training', published: true)
    @tariffs = Tariff.all.order(sort_order: :asc)
  end
end
