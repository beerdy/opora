class ReviewsController < ApplicationController
  def index
    @reviews = Review.where(published: true).with_attached_photo.order(:sort_order)
  end
end
