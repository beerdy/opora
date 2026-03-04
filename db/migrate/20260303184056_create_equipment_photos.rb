class CreateEquipmentPhotos < ActiveRecord::Migration[7.0]
  def change
    create_table :equipment_photos do |t|
      t.string :alt_text
      t.boolean :published, default: true
      t.integer :sort_order

      t.timestamps
    end
  end
end
