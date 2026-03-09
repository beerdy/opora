ActiveAdmin.register Certificate do
  menu label: "Сертификаты и дипломы", priority: 9
  permit_params :title, :published, :sort_order, :image

  remove_filter :image_attachment
  remove_filter :image_blob

  index do
    selectable_column
    id_column
    column :image do |cert|
      if cert.image.attached?
        image_tag cert.image, style: 'height: 50px; width: auto; object-fit: contain; border-radius: 4px;'
      end
    end
    column :title
    column :published
    column :sort_order
    column :created_at
    actions
  end

  filter :title
  filter :published
  filter :sort_order

  form do |f|
    f.inputs do
      f.input :title, hint: "Название для внутреннего использования (SEO alt)"
      f.input :image, as: :file, hint: f.object.image.attached? ? image_tag(f.object.image, style: 'max-width: 200px; border-radius: 8px; display: block; margin-top: 10px;') : "Загрузите изображение сертификата"
      f.input :published
      f.input :sort_order
    end
    f.actions
  end

  show do
    attributes_table do
      row :image do |cert|
        if cert.image.attached?
          image_tag cert.image, style: 'max-width: 400px; border-radius: 12px;'
        end
      end
      row :title
      row :published
      row :sort_order
      row :created_at
      row :updated_at
    end
  end
end
