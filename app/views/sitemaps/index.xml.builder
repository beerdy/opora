xml.instruct!
xml.urlset xmlns: "http://www.sitemaps.org/schemas/sitemap/0.9" do
  # Home / Training Page
  xml.url do
    xml.loc root_url
    xml.lastmod Time.current.to_date
    xml.changefreq "weekly"
    xml.priority 1.0
  end

  # Products Catalog
  xml.url do
    xml.loc products_url
    xml.lastmod Product.maximum(:updated_at)&.to_date || Time.current.to_date
    xml.changefreq "daily"
    xml.priority 0.9
  end

  # Reviews Page
  xml.url do
    xml.loc reviews_url
    xml.lastmod Review.maximum(:created_at)&.to_date || Time.current.to_date
    xml.changefreq "weekly"
    xml.priority 0.8
  end

  # Individual Products
  @products.each do |product|
    xml.url do
      xml.loc product_url(product)
      xml.lastmod product.updated_at.to_date
      xml.changefreq "weekly"
      xml.priority 0.7
    end
  end
end
