require 'open-uri'
require 'json'

puts "🚀 Starting database seed in #{Rails.env} environment..."

# 1. Settings
puts "⚙️  Updating Settings..."
Setting.instance.update!(
  phone: '+7 (911) 911-00-00',
  whatsapp: '79119110000',
  vk: 'https://vk.com/citylazer48',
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
  page.title = 'Обучение лазерной эпиляции в г. [[город]]'
  page.published = true
  page.meta_title = 'Обучение лазерной эпиляции в [[город]] | CITY LAZER 48'
  page.meta_description = 'Профессиональное обучение лазерной эпиляции в г. [[город]]. Теория и практика на современных диодных лазерах. Выдача сертификата.'
  page.body = '<p>Подробная программа обучения в городе [[город]]...</p>' 
end

Page.find_or_create_by!(slug: 'delivery') do |page|
  page.title = 'Доставка и оплата'
  page.published = true
  page.meta_title = 'Доставка аппаратов по России'
  page.body = '<p>Мы осуществляем доставку по всей России...</p>'
end

# 4. Tariffs
puts "🏷️  Seeding Tariffs..."
tariffs_data = [
  {
    name: "ОНЛАЙН СТАНДАРТ",
    description: "Базовая онлайн теория и практика из г. [[город]]",
    price_cents: 2000000,
    features: "Теоретическая часть\nПрактическая часть: подмышечные впадины, тотальное бикини, руки и ноги полностью\nВыдача именного сертификата"
  },
  {
    name: "ОНЛАЙН VIP",
    description: "Максимум знаний и бонусов онлайн из г. [[город]]",
    price_cents: 3000000,
    features: "Расширенная теоретическая часть\nПрактическая часть: лицо, подмышечные впадины, тотальное бикини, руки и ноги полностью\nВыдача именного сертификата\nВыдача свидетельства по профессии «Косметик-эстетист по уходу за телом», с занесением в реестр ФИС ФРДО\nБОНУС: Маркетинг (как найти новых клиентов) + Методичка по подбору параметров"
  },
  {
    name: "СТАНДАРТ ",
    description: "Индивидуальный старт в профессии в г. [[город]]",
    price_cents: 2000000,
    features: "Очное индивидуальное обучение\nТеоретическая часть\nПрактическая часть: подмышечные впадины, тотальное бикини, голени\nСопровождение преподавателя в течении 3-х месяцев\nВыдача именного сертификата"
  },
  {
    name: "МАСТЕР",
    description: "Углубленная практика всех зон в г. [[город]]",
    price_cents: 3000000,
    features: "Очное индивидуальное обучение\nРасширенная теоретическая часть\nПрактическая часть: лицо, тотальное бикини, руки и ноги полностью, подмышечные впадины, пальцы рук и ног\nСопровождение преподавателя в течение 6-и месяцев\nВыдача именного сертификата\nВыдача свидетельства по профессии «Косметик-эстетист по уходу за телом», с занесением в ФИС ФРДО"
  },
  {
    name: "ПРОФИ",
    description: "Премиальный интенсив для запуска студии в г. [[город]]",
    price_cents: 4000000,
    features: "Двухдневное очное индивидуальное обучение\nРасширенная теоретическая часть\nПрактическая часть женщины: лицо, тотальное бикини, руки и ноги полностью, подмышечные впадины, пальцы рук и ног\nПрактическая часть мужчины: бикини, подмышечные впадины, лицо, грудь или спина (на выбор)\nСопровождение преподавателя в течение 6-и месяцев\nВыдача именного сертификата\nВыдача свидетельства по профессии «Косметик-эстетист по уходу за телом», с занесением в ФИС ФРДО"
  },
  {
    name: "ГРУППОВОЕ ОБУЧЕНИЕ ",
    description: "Эффективная практика в мини-группе в г. [[город]]",
    price_cents: 1500000,
    features: "Очное групповое обучение (3 человека)\nТеоретическая часть\nПрактическая часть: подмышечные впадины, тотальное бикини, руки и ноги полностью\nВыдача именного сертификата\nВыдача свидетельства по профессии «Косметик-эстетист по уходу за телом», с занесением в реестр ФИС ФРДО (Доп. услуга)"
  },
]
["Липецк", "Воронеж", "Москва"].each do |city|
  tariffs_data.each_with_index do |data, index|
    slug = "#{city} #{data[:name]}".to_slug.normalize(transliterations: :russian).to_s
    tariff = Tariff.find_or_initialize_by(slug: slug)
    tariff.assign_attributes(**data, city: city, sort_order: index)
    tariff.save!
    puts "  Created/Updated tariff: #{data[:name]} (#{city})"
  end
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

    ["Липецк", "Воронеж", "Москва"].each do |city|
      slug = "#{city} #{name}".to_slug.normalize(transliterations: :russian).to_s
      product = Product.find_or_initialize_by(slug: slug)
      product.city = city
      product.model = model
      product.name = name
      product.price_cents = (price.to_i * 100) 
      product.published = true
      product.description = desc
      product.save!
      puts "    Saved product: #{name} (#{city})"

      if images.any? && !product.images.attached?
        puts "    Downloading images for #{name} (#{city})..."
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
end

# 6. Reviews
puts "⭐ Seeding Reviews..."
review_images_dir = Rails.root.join('docs', 'images', 'reviews')
puts "  Looking for images in: #{review_images_dir}"

unless Dir.exist?(review_images_dir)
  puts "  ⚠️  DIRECTORY NOT FOUND! Listing parent directory:"
  puts `ls -R #{Rails.root.join('docs')}`
else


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
    
    author = author_base[i % author_base.size]
    slug = "#{author}-#{filename}".to_slug.normalize(transliterations: :russian).to_s
    review = Review.find_or_initialize_by(slug: slug)
    review.sort_order = i + 1
    review.author = author
    review.body = review_texts[i % review_texts.size]
    review.published = true
    
    review.photo.attach(io: File.open(file_path), filename: filename) unless review.photo.attached?
    review.save!
    puts "  Created/Updated review ##{i+1}: #{filename}"
  end
end

# 7. Equipment Photos
puts "📸 Seeding Equipment Photos..."
equipment_images_dir = Rails.root.join('db', 'seeds', 'equipment_photos')

if Dir.exist?(equipment_images_dir)
  images = Dir.glob(equipment_images_dir.join('*')).reject { |f| File.directory?(f) }.sort
  
  images.each_with_index do |file_path, i|
    filename = File.basename(file_path)
    alt_text = "Обучение на лазерном аппарате #{i+1}, Липецк"
    slug = alt_text.to_slug.normalize(transliterations: :russian).to_s
    
    photo = EquipmentPhoto.find_or_initialize_by(slug: slug)
    photo.alt_text = alt_text
    photo.published = true
    photo.sort_order = i + 1
    
    photo.image.attach(io: File.open(file_path), filename: filename) unless photo.image.attached?
    photo.save!
    puts "  Created/Updated Equipment Photo ##{i+1}: #{filename}"
  end
else
  puts "  ⚠️  Equipment photos directory not found: #{equipment_images_dir}"
end

# 8. Audience Items
puts "👥 Seeding Audience Items..."

audience_data = [
  { title: "Новичкам в бьюти", description: "Идеальный старт или расширение услуг вашего бизнеса в г. [[город]]." },
  { title: "Действующим мастерам", description: "Идеальный старт в г. [[город]]." },
  { title: "Владельцам студий", description: "Идеальный старт или расширение услуг вашего бизнеса." }
]

audience_data.each_with_index do |data, idx|
  slug = data[:title].to_slug.normalize(transliterations: :russian).to_s
  item = AudienceItem.find_or_initialize_by(slug: slug)
  item.assign_attributes(
    title: data[:title],
    description: data[:description],
    sort_order: idx + 1,
    published: true
  )
  item.save!
  puts "  Created/Updated Audience Item ##{idx + 1}: #{data[:title]}"
end

# 9. Certificates
puts "📜 Seeding Certificates..."
certificates_dir = Rails.root.join('db', 'seeds', 'certificates')

if Dir.exist?(certificates_dir)
  images = Dir.glob(certificates_dir.join('*')).reject { |f| File.directory?(f) }.sort
  
  images.each_with_index do |file_path, i|
    filename = File.basename(file_path)
    title = "Пример сертификата #{i+1}"
    slug = title.to_slug.normalize(transliterations: :russian).to_s
    
    cert = Certificate.find_or_initialize_by(slug: slug)
    cert.title = title
    cert.published = true
    cert.sort_order = i + 1
    
    cert.image.attach(io: File.open(file_path), filename: filename) unless cert.image.attached?
    cert.save!
    puts "  Created/Updated Certificate ##{i+1}: #{filename}"
  end
else
  puts "  ⚠️  Certificates directory not found: #{certificates_dir}"
end

puts "✅ Seeding completed!"
