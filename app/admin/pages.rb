ActiveAdmin.register Page do
  menu label: "Страницы сайта", priority: 5
  permit_params :slug, :title, :published, :body, :hero_image, :meta_title, :meta_description

  index do
    selectable_column
    id_column
    column :title
    column :slug
    column :published
    column :created_at do |page|
      page.created_at.strftime("%B %d, %Y %H:%M")
    end
    actions
  end

  filter :title
  filter :slug
  filter :published
  filter :created_at

  form do |f|
    f.tabs do
      f.tab 'Content' do
        f.inputs do
          f.input :title
          f.input :slug
          f.input :published
          f.input :hero_image, as: :file
          f.rich_text_area :body
        end
      end

      f.tab 'SEO & Meta' do
        f.inputs "Search Engine Optimization" do
          f.input :meta_title, hint: "Title tag (<title>). Recommended length: 50-60 characters."
          f.input :meta_description, as: :text, input_html: { rows: 4 }, hint: "Meta description. Recommended length: 150-160 characters."
        end
      end
    end
    f.actions
  end

  show do
    attributes_table do
      row :title
      row :slug
      row :published
      row :meta_title
      row :meta_description
      row :hero_image do |page|
        if page.hero_image.attached?
          image_tag page.hero_image, class: 'w-20'
        end
      end
      row :body do |page|
        page.body
      end
    end
  end
end
