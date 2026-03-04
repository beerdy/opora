ActiveAdmin.register Review do
  menu label: "Отзывы учеников", priority: 7
  permit_params :author, :body, :published, :sort_order, :photo

  remove_filter :photo_attachment
  remove_filter :photo_blob

  index do
    selectable_column
    id_column
    column :photo, sortable: false do |review|
      if review.photo.attached?
        image_tag review.photo, style: 'height: 50px; width: 50px; object-fit: cover; border-radius: 4px;'
      end
    end
    column :author
    column :body do |review|
      truncate(review.body, length: 50)
    end
    column :published
    column :sort_order
    actions
  end

  form do |f|
    f.inputs do
      f.input :author
      f.input :body
      f.input :published
      f.input :sort_order
      f.input :photo, as: :file, hint: f.object.photo.attached? ? image_tag(f.object.photo, style: 'max-width: 150px; border-radius: 4px; display: block; margin-top: 10px;') : nil
    end
    f.actions
  end

  show do
    attributes_table do
      row :photo do |review|
        if review.photo.attached?
          image_tag review.photo, style: 'max-width: 300px; border-radius: 8px;'
        end
      end
      row :author
      row :body
      row :published
      row :sort_order
      row :created_at
      row :updated_at
    end
  end
end
