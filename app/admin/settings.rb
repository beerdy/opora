ActiveAdmin.register Setting do
  menu label: "Контакты и Настройки", priority: 100
  permit_params :phone, :whatsapp, :telegram, :vk, :email, :city, :address, :inn, :ogrn, :max_link

  actions :all, except: [:new, :destroy, :create]

  controller do
    def index
      redirect_to edit_admin_setting_path(Setting.instance)
    end
  end

  form do |f|
    f.inputs "Contacts" do
      f.input :phone
      f.input :whatsapp, label: "WhatsApp (Number only)"
      f.input :max_link, label: "MAX Profile Link (or Invite Link)"
      # telegram removed due to preferring VK everywhere
      f.input :vk
      f.input :email
    end
    f.inputs "Address & Legal" do
      f.input :city
      f.input :address
      f.input :inn
      f.input :ogrn
    end
    f.actions
  end
end
