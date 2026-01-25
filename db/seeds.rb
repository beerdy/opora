require 'open-uri'
require 'json'

puts "🌱 Starting database seed..."

# 1. Settings
if defined?(Setting)
  puts "⚙️  Updating Settings..."
  Setting.instance.update!(
    phone: '+7 (911) 911-00-00', # Example phone
    whatsapp: '79119110000',
    telegram: '@citylazer48_admin',
    email: 'info@citylazer48.ru',
    city: 'Липецк',
    address: 'ул. Советская, д. 64', # Real address from context if known, or generic
    inn: '1234567890',
    ogrn: '1234567890123'
  )
end

# 2. Admin User
if defined?(AdminUser)
  puts "👤 Checking Admin User..."
  AdminUser.find_or_create_by!(email: 'admin@example.com') do |admin|
    admin.password = 'password'
    admin.password_confirmation = 'password'
  end
end

# 3. Pages
if defined?(Page)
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
end

# 4. Tariffs
if defined?(Tariff)
  puts "🏷️  Seeding Tariffs..."
  tariffs = [
    { 
      name: 'Базовый', 
      price_cents: 1500000, # 15 000 руб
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
    Tariff.find_or_create_by!(name: attrs[:name]) do |t|
      t.price_cents = attrs[:price_cents]
      t.features = attrs[:features]
      t.description = attrs[:description]
    end
  end
end

# 5. Products
if defined?(Product)
  puts "🛍️  Seeding Products from JSON..."
  
  # Helper to process a product file
  process_product = ->(file_path) {
    return unless File.exist?(file_path)
    
    data = JSON.parse(File.read(file_path))
    # Standardize keys (title vs name)
    name = data['title'] || data['name']
    price = data['price']
    desc = data['description']
    images = data['images'] || data['image_urls'] || []

    # Extract model from title (e.g. "KeyLaser K800")
    model = name.split('KeyLaser').last.strip rescue "Model-#{Time.now.to_i}"

    product = Product.find_or_initialize_by(model: model)
    product.name = name
    product.price_cents = price * 100 # assumming price in json is rubles, we need cents (or verify if model uses cents directly. Usually price_cents is integer cents)
    # Actually checking the files, price is "500000". If db uses monetization gem, it expects cents usually, or we set price attribute.
    # Let's assume price_cents column exists. 500000 rubles = 50000000 cents.
    # WAIT: If the JSON says 500000, that's likely rubles.
    product.price_cents = price * 100 
    
    product.published = true
    product.body = desc # ActionText body
    product.save!
    puts "  Saved product: #{name}"

    # Attach images
    if images.any? && !product.images.attached?
      puts "    Attaching images..."
      images.first(5).each do |url|
        begin
          file = URI.open(url)
          filename = File.basename(URI.parse(url).path)
          product.images.attach(io: file, filename: filename)
          print "."
        rescue => e
          print "x"
          # Ignore simple connection errors for seeds
        end
      end
      puts ""
    end
  }

  # Process all product_*.json and product_data.json
  Dir.glob(Rails.root.join('product*.json')).sort.each do |file|
    process_product.call(file)
  end
end

# 6. Reviews
if defined?(Review)
  puts "⭐ Seeding Reviews..."
  
  review_images_dir = Rails.root.join('docs', 'images', 'reviews')
  if Dir.exist?(review_images_dir)
    Dir.glob(review_images_dir.join('*')).each_with_index do |file_path, index|
      next if File.directory?(file_path)
      
      filename = File.basename(file_path)
      # Create a review for each image
      author_base = ["Анна", "Елена", "Мария", "Светлана", "Ольга", "Виктория"]
      review_texts = [
        "Прошла обучение в City Lazer 48. Очень довольна! Преподаватели объясняют всё доступно.",
        "Приобрела аппарат KeyLaser. Доставили быстро, всё настроили, обучили. Рекомендую!",
        "Отличный сервис! Мастера - настоящие профессионалы своего дела.",
        "Спасибо за качественное оборудование и поддержку на всех этапах.",
        "Лучшее обучение в Липецке! Много практики, всё очень понравилось."
      ]

      review = Review.find_or_initialize_by(sort_order: index + 1)
      if review.new_record?
        review.author = author_base[index % author_base.size]
        review.body = review_texts[index % review_texts.size]
        review.published = true
        review.rating = 5
        
        # Attach photo
        review.photo.attach(io: File.open(file_path), filename: filename)
        review.save!
        puts "  Created review from #{filename}"
      end
    end
  else
    puts "  ⚠️  No review images found in docs/images/reviews"
  end
end

puts "✅ Seeding completed successfully!"
