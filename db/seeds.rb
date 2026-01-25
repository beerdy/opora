# Settings
if defined?(Setting)
  setting = Setting.instance
  setting.update!(
    phone: '+7 (999) 000-00-00',
    whatsapp: '79990000000',
    telegram: '@vpsbeauty',
    email: 'info@vps-beauty.ru',
    city: 'Москва',
    address: 'ул. Примерная, д. 1',
    inn: '1234567890',
    ogrn: '1234567890123'
  )
  puts "Settings updated"
end

# Pages
if defined?(Page)
  Page.find_or_create_by!(slug: 'training') do |page|
    page.title = 'Обучение лазерной эпиляции'
    page.published = true
    page.meta_title = 'Обучение лазерной эпиляции | VPS Beauty'
    page.meta_description = 'Профессиональное обучение лазерной эпиляции с сертификатом.'
    page.body = '<h2>Добро пожаловать на курс</h2><p>Здесь будет подробное описание курса, которое вы можете изменить в админке.</p>'
  end
  puts "Training page created"

  Page.find_or_create_by!(slug: 'equipment') do |page|
    page.title = 'Купить аппарат для лазерной эпиляции'
    page.published = true
    page.meta_title = 'Каталог диодных лазеров | VPS Beauty'
    page.meta_description = 'Продажа аппаратов для лазерной эпиляции с доставкой по РФ.'
    # page.body is typically not used for the catalog index but can be for SEO text at bottom
  end
  puts "Equipment page created"
end

# Products
if defined?(Product)
  products = [
    { name: 'Keylaser K808C', model: 'K808C', price: 0 },
    { name: 'Keylaser K808PRO', model: 'K808PRO', price: 0 },
    { name: 'Keylaser K800', model: 'K800', price: 0 },
    { name: 'Keylaser K17', model: 'K17', price: 0 },
    { name: 'Keylaser K22', model: 'K22', price: 0 },
    { name: 'Keylaser K18', model: 'K18', price: 0 }
  ]

  products.each do |attrs|
    product = Product.find_or_create_by!(model: attrs[:model])
    product.update!(
      name: attrs[:name],
      published: true,
      price_cents: attrs[:price],
      short_description: "Мощный диодный лазер #{attrs[:name]} для эффективной эпиляции."
    )
  end
  puts "Products created"
end

# Admin User
if defined?(AdminUser)
  AdminUser.create!(email: 'admin@example.com', password: 'password', password_confirmation: 'password') if AdminUser.where(email: 'admin@example.com').empty?
  puts "Admin user check complete"
end
