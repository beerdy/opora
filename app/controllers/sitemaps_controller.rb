class SitemapsController < ApplicationController
  def index
    @host = "#{request.protocol}#{request.host}"
    @products = Product.where(published: true)
    
    respond_to do |format|
      format.xml
    end
  end
end
