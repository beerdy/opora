require 'open-uri'
require 'json'

$stdout.sync = true
puts "Starting import script..."

# Helper to import products
def import_product(file_path)
  unless File.exist?(file_path)
    puts "File not found: #{file_path}" 
    return
  end

  data = JSON.parse(File.read(file_path))
  # Handle array or object
  data = data.is_a?(Array) ? data.first : data

  puts "Importing: #{data['title']}"

  # Sanitize price (string to int)
  price_val = data['price'].to_s.gsub(/[^\d]/, '').to_i
  
  # Format description: convert to simple HTML
  description_html = data['description'].split("\n\n").map { |para| "<p>#{para.gsub("\n", "<br>")}</p>" }.join

  product = Product.find_or_initialize_by(name: data['title'])
  product.price_cents = price_val * 100 # Assuming monetize handles cents
  product.short_description = data['description'].lines.first(2).join.strip # First 2 lines as short desc
  product.description = description_html
  product.published = true
  puts "  Validating..."
  if product.valid?
    puts "  Product is valid."
  else
    puts "  Product INVALID: #{product.errors.full_messages.join(', ')}"
  end

  begin
    if product.save
      puts "  Saved successfully."
    else
      puts "  Failed to save (boolean): #{product.errors.full_messages.join(', ')}"
    end
  rescue StandardError => e
    puts "  CRITICAL ERROR saving #{data['title']}: #{e.class} - #{e.message}"
    # puts e.backtrace.first(10).join("\n")
    return
  end

  # Attach images - purge old first
  product.images.purge

  image_source = data['images'] || data['image_urls']
  # Normalize to array
  if image_source.is_a?(Hash)
    list = []
    list << image_source['main'] if image_source['main']
    list += image_source['gallery'] if image_source['gallery']
    unique_list = list.uniq.compact
  elsif image_source.is_a?(Array)
    unique_list = image_source.uniq.compact
  else
    unique_list = []
  end

  puts "  Found #{unique_list.size} images to attach."

  unique_list.each_with_index do |url, index|
    max_retries = 3
    retries = 0

    begin
      puts "  Downloading image #{index+1}/#{unique_list.size}"
      # Add timeouts to prevent hanging and retry logic
      downloaded_image = URI.open(url, open_timeout: 20, read_timeout: 20)
      product.images.attach(io: downloaded_image, filename: "product_#{product.id}_#{index}.jpg")
    rescue OpenURI::HTTPError, Net::OpenTimeout, Net::ReadTimeout, SocketError => e
      if retries < max_retries
        retries += 1
        puts "  Failed to download #{url}: #{e.message}. Retrying (#{retries}/#{max_retries})..."
        sleep 2
        retry
      else
        puts "  Failed to download #{url} after #{max_retries} retries: #{e.message}"
      end
    rescue => e
      puts "  Failed to download #{url}: #{e.message}"
    end
  end

  puts "  Done!"
end

# Import all 6 files
# They are in rails root now
# product_data.json is #1
import_product("product_data.json")

(2..6).each do |i|
  import_product("product_#{i}.json")
end

puts "Import completed."
