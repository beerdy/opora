ActiveAdmin.register Tariff do
  permit_params :name, :price_cents, :sort_order, :description, :features

  index do
    selectable_column
    id_column
    column :name
    column :price_cents
    column :sort_order
    column :created_at do |tariff|
      tariff.created_at.strftime("%B %d, %Y %H:%M")
    end
    actions
  end

  filter :name
  filter :price_cents

  form do |f|
    f.inputs do
      f.input :name
      f.input :price_cents, hint: "Price in RUB works best"
      f.input :sort_order
      f.rich_text_area :description
      f.input :features, as: :text, hint: "List features one per line"
    end
    f.actions
  end

  show do
    attributes_table do
      row :name
      row :price_cents
      row :sort_order
      row :description do |tariff|
        tariff.description
      end
      row :features
      row :created_at
      row :updated_at
    end
  end
end
