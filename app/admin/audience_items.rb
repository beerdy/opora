ActiveAdmin.register AudienceItem do
  menu label: "Целевая аудитория", priority: 3
  permit_params :title, :description, :published, :sort_order

  filter :title
  filter :description
  filter :published
  filter :sort_order
  filter :created_at

  index do
    selectable_column
    id_column
    column :title
    column :description
    column :sort_order
    column :published
    actions
  end

  form do |f|
    f.inputs do
      f.input :title
      f.input :description
      f.input :sort_order
      f.input :published
    end
    f.actions
  end
end
