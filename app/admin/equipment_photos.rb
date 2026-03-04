ActiveAdmin.register EquipmentPhoto do
  menu label: "Оборудование (Фото)", priority: 4
  permit_params :alt_text, :published, :sort_order, :image

  filter :alt_text
  filter :published
  filter :sort_order
  filter :created_at

  index do
    selectable_column
    id_column
    column :image do |photo|
      if photo.image.attached?
        image_tag url_for(photo.image), style: "max-height: 100px; max-width: 100px;"
      end
    end
    column :alt_text
    column :sort_order
    column :published
    actions
  end

  form do |f|
    f.inputs do
      f.input :alt_text
      f.input :sort_order
      f.input :published
      f.input :image, as: :file, hint: f.object.image.attached? ? image_tag(url_for(f.object.image), style: "max-height: 100px;") : content_tag(:span, "Нет фото")
    end
    f.actions
  end
end
