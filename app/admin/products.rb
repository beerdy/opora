ActiveAdmin.register Product do
  menu label: "Аппараты (Товары)", priority: 6
  permit_params :name, :model, :price_cents, :short_description, :published, :sort_order, :description, :meta_title, :meta_description, :city, images: []
  
  index do
    selectable_column
    id_column
    column :name
    column :model
    column "Город", :city, sortable: :city
    column :price do |product|
      product.price.format
    end
    column :published
    column :sort_order
    actions
  end

  filter :name
  filter :model
  filter :city, as: :select, collection: ['Липецк', 'Воронеж', 'Москва']
  filter :published

  form do |f|
    f.tabs do
      f.tab 'Product Details' do
        f.inputs do
          f.input :city, as: :select, collection: ['Липецк', 'Воронеж', 'Москва']
          f.input :name
          f.input :model
          f.input :price, hint: "Price in RUB works best"
          f.input :short_description
          f.input :published
          f.input :sort_order
          
          f.input :images, as: :file, input_html: { multiple: true }, label: "Add Images (Appends to existing)"
          if f.object.images.attached?
            li class: "input" do
              label "Current Images"
              div class: "text-gray-500 text-sm italic" do
                "Use the sidebar to manage individual images."
              end
            end
          end
  
          f.rich_text_area :description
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

  sidebar "Product Images", only: [:edit] do
    if resource.images.attached?
      ul class: "flex flex-col gap-4" do
        resource.images.each do |img|
          li class: "border-b pb-4 last:border-0" do
            div class: "mb-2" do
              button_tag type: "button",
                         class: "aa-image-preview",
                         data: { image_modal_target: url_for(img) } do
                image_tag img, class: 'aa-image-preview__img', alt: resource.name
              end
            end
            div class: "text-center" do
              # Standard Rails delete button; Turbo is disabled for admin pages (active_admin.js).
              button_to "Delete Image", delete_image_admin_product_path(resource, image_id: img.id),
                        method: :delete,
                        data: { confirm: "Are you sure you want to delete this image?", turbo: false },
                        class: "button text-red-700 bg-red-100 hover:bg-red-200 w-full text-center justify-center cursor-pointer"
            end
          end
        end
      end
    else
      div "No images attached."
    end
  end

  show do
    attributes_table do
      row :name
      row :model
      row :city
      row :price do |product|
        product.price.format
      end
      row :short_description
      row :published
      row :sort_order
      row :images do |product|
        ul do
          product.images.each do |img|
            li class: "inline-block mr-2" do
              image_tag img, class: 'h-20'
            end
          end
        end
      end
      row :description do |product|
        product.description
      end
    end
  end

  action_item :copy, only: :show do
    link_to "Создать копию", copy_admin_product_path(resource), method: :post, data: { confirm: "Создать точную копию этого аппарата?" }
  end

  member_action :copy, method: :post do
    original = Product.find(params[:id])
    copy = original.dup
    copy.name = "#{original.name} (Копия)"
    copy.slug = nil # Force new slug generation
    copy.published = false
    
    if copy.save
      # Copy ActionText description
      if original.description.present?
        copy.update(description: original.description.body)
      end
      
      # Copy ActiveStorage images
      original.images.each do |image|
        copy.images.attach(image.blob)
      end
      
      redirect_to edit_admin_product_path(copy), notice: "Аппарат успешно скопирован. Проверьте данные и нажмите Сохранить."
    else
      redirect_to admin_product_path(original), alert: "Ошибка при копировании аппарата."
    end
  end

  member_action :delete_image, method: [:get, :post, :delete] do
    puts ">>> DELETE IMAGE ACTION REACHED"
    puts ">>> Image ID: #{params[:image_id]}"
    begin
      image = ActiveStorage::Attachment.find(params[:image_id])
      image.purge
      puts ">>> Image purged successfully"
      flash[:notice] = "Image deleted successfully."
    rescue => e
      puts ">>> Error deleting image: #{e.message}"
      flash[:alert] = "Error deleting image: #{e.message}"
    end
    redirect_back(fallback_location: edit_admin_product_path(resource))
  end

  controller do
    def update
      # Separate images param to handle appending
      if params[:product] && params[:product][:images]
        new_images = params[:product][:images]
        # Remove images from params to prevent overwriting
        params[:product].delete(:images)
        
        # Verify resource finding (ActiveAdmin standard)
        resource = find_resource
        
        # Attach new images (appends by default with .attach)
        resource.images.attach(new_images)
      end
      
      # Proceed with standard update for other attributes
      super
    end
  end
end
