require 'open-uri'
require 'json'

puts "🚀 Starting database seed in #{Rails.env} environment..."

# 1. Settings
puts "⚙️  Updating Settings..."
Setting.instance.update!(
  phone: '+7 (911) 911-00-00',
  whatsapp: '79119110000',
  telegram: '@citylazer48_admin',
  email: 'info@citylazer48.ru',
  city: 'Липецк',
  address: 'ул. Советская, д. 64',
  inn: '1234567890',
  ogrn: '1234567890123'
)

# 2. Admin User
puts "👤 Checking Admin User..."
AdminUser.find_or_create_by!(email: 'admin@example.com') do |admin|
  admin.password = 'password'
  admin.password_confirmation = 'password'
end

# 3. Pages
puts "📄 Seeding Pages..."
Page.find_or_create_by!(slug: 'training') do |page|
  page.title = 'Обучение лазерной эпиляции'
  page.published = true
  page.meta_title = 'Обучение лазерной эпиляции в Липецке | CITY LAZER 48'
  page.meta_description = 'Профессиональное обучение лазерной эпиляции. Теория и практика на современных диодных лазерах. Выдача сертификата.'
  page.body = '<p>Подробная программа обучения...</p>' 
end

Page.find_or_create_by!(slug: 'delivery') do |page|
  page.title = 'Доставка и оплата'
  page.published = true
  page.meta_title = 'Доставка аппаратов по России'
  page.body = '<p>Мы осуществляем доставку по всей России...</p>'
end

# 4. Tariffs
puts "🏷️  Seeding Tariffs..."
# Clear old tariffs to force update
Tariff.destroy_all
tariffs = [
  { 
    name: 'Базовый', 
    price_cents: 1500000, 
    features: "Теоретический блок\nПрактическая отработка на модели\nВыдача сертификата", 
    description: 'Идеально для новичков' 
  },
  { 
    name: 'Продвинутый', 
    price_cents: 2500000, 
    features: "Всё из Базового\nМаркетинг и продвижение\nЮридические аспекты", 
    description: 'Для тех, кто открывает студию' 
  },
  { 
    name: 'VIP Наставничество', 
    price_cents: 5000000, 
    features: "Личное сопровождение 1 месяц\nПомощь в подборе оборудования\nРазбор кейсов", 
    description: 'Полное погружение в бизнес' 
  }
]

tariffs.each do |attrs|
  Tariff.create!(
    name: attrs[:name],
    price_cents: attrs[:price_cents],
    features: attrs[:features],
    description: attrs[:description]
  )
  puts "  Created tariff: #{attrs[:name]}"
end

# 5. Products
puts "🛍️  Seeding Products from JSON..."
Dir.glob(Rails.root.join('product*.json')).sort.each do |file_path|
  puts "  Processing: #{File.basename(file_path)}"
  parsed_content = JSON.parse(File.read(file_path))
  
  # Normalize to array (product_data.json is [{}], others are {})
  items = parsed_content.is_a?(Array) ? parsed_content : [parsed_content]

  items.each do |data|
    name = data['title'] || data['name']
    price = data['price']
    desc = data['description']
    images = data['images'] || data['image_urls'] || []

    model = name.split('KeyLaser').last.strip rescue "Model-#{Time.now.to_i}"

    product = Product.find_or_initialize_by(model: model)
    product.name = name
    product.price_cents = (price.to_i * 100) 
    product.published = true
    product.description = desc
    product.save!
    puts "    Saved product: #{name}"

    if images.any? && !product.images.attached?
      puts "    Downloading images..."
      images.first(5).each do |url|
        begin
          file = URI.open(url)
          filename = File.basename(URI.parse(url).path)
          product.images.attach(io: file, filename: filename)
          print "."
        rescue => e
          print "x"
        end
      end
      puts ""
    end
  end
end

# 6. Reviews
puts "⭐ Seeding Reviews..."
review_images_dir = Rails.root.join('docs', 'images', 'reviews')
puts "  Looking for images in: #{review_images_dir}"

unless Dir.exist?(review_images_dir)
  puts "  ⚠️  DIRECTORY NOT FOUND! Listing parent directory:"
  puts `ls -R #{Rails.root.join('docs')}`
else
  # Clear old reviews
  Review.destroy_all
  puts "  Deleted old reviews."

  files = Dir.glob(review_images_dir.join('*')).reject { |f| File.directory?(f) }
  puts "  Found #{files.count} images."

  if files.empty?
    puts "  ⚠️  No images found in directory!"
  end

  author_base = ["Анна", "Елена", "Мария", "Светлана", "Ольга", "Виктория", "Татьяна", "Наталья"]
  review_texts = [
    "Прошла обучение в City Lazer 48. Очень довольна!",
    "Приобрела аппарат KeyLaser. Доставили быстро.",
    "Отличный сервис! Мастера - профессионалы.",
    "Спасибо за качественное оборудование.",
    "Лучшее обучение в Липецке!",
    "Аппарат окупился за 2 месяца.",
    "Очень подробное обучение, никакой воды."
  ]

  files.each_with_index do |file_path, i|
    filename = File.basename(file_path)
    
    review = Review.new
    review.sort_order = i + 1
    review.author = author_base[i % author_base.size]
    review.body = review_texts[i % review_texts.size]
    review.published = true
    review.rating = 5
    
    review.photo.attach(io: File.open(file_path), filename: filename)
    review.save!
    puts "  Created review ##{i+1}: #{filename}"
  end
end

puts "✅ Seeding completed!"
