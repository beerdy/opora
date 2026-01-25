class ProductsController < ApplicationController
  def index
    @page = Page.find_by(slug: 'equipment', published: true)
    @products = Product.where(published: true).order(:sort_order)
  end

  def show
    @product = Product.find(params[:id])
    @page = Page.find_by(slug: 'equipment', published: true)
  end
end
