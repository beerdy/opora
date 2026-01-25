class CreateSettings < ActiveRecord::Migration[7.0]
  def change
    create_table :settings do |t|
      t.string :phone
      t.string :whatsapp
      t.string :telegram
      t.string :vk
      t.string :email
      t.string :city
      t.string :address
      t.string :inn
      t.string :ogrn
      t.timestamps
    end
  end
end
