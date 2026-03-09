ActiveAdmin.register Tariff do
  menu label: "Тарифы обучения", priority: 8
  permit_params :name, :price_cents, :sort_order, :description, :features, :city

  index do
    selectable_column
    id_column
    column :name
    column :price do |tariff|
      tariff.price.format
    end
    column "Город", :city, sortable: :city
    column :sort_order
    column :created_at do |tariff|
      tariff.created_at.strftime("%B %d, %Y %H:%M")
    end
    actions do |tariff|
      item "Копировать", copy_admin_tariff_path(tariff), method: :post, class: "member_link", data: { confirm: "Копировать тариф?" }
    end
  end

  filter :name
  filter :city, as: :select, collection: ['Липецк', 'Воронеж', 'Москва']
  filter :price_cents

  form do |f|
    f.inputs do
      f.input :city, as: :select, collection: ['Липецк', 'Воронеж', 'Москва']
      f.input :name
      f.input :price, hint: "Price in RUB works best"
      f.input :sort_order
      f.input :description, as: :text, input_html: { rows: 2 }, hint: "Короткий подзаголовок тарифа"
      f.input :features, as: :text, hint: "List features one per line"
    end
    f.actions
  end

  show do
    attributes_table do
      row :name
      row :price do |tariff|
        tariff.price.format
      end
      row :city
      row :sort_order
      row :description do |tariff|
        tariff.description
      end
      row :features
      row :created_at
      row :updated_at
    end
  end

  action_item :copy, only: :show do
    link_to "Создать копию", copy_admin_tariff_path(resource), method: :post, data: { confirm: "Создать точную копию этого тарифа?" }
  end

  member_action :copy, method: :post do
    original = Tariff.find(params[:id])
    copy = original.dup
    copy.name = "#{original.name} (Копия)"
    copy.slug = nil # Force new slug generation
    
    if copy.save
      redirect_to edit_admin_tariff_path(copy), notice: "Тариф успешно скопирован. Проверьте данные и нажмите Сохранить."
    else
      redirect_to admin_tariff_path(original), alert: "Ошибка при копировании тарифа."
    end
  end
end
