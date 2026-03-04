class AddSlugToContentModels < ActiveRecord::Migration[7.0]
  def change
    add_column :products, :slug, :string
    add_index :products, :slug, unique: true

    add_column :tariffs, :slug, :string
    add_index :tariffs, :slug, unique: true

    add_column :reviews, :slug, :string
    add_index :reviews, :slug, unique: true

    add_column :audience_items, :slug, :string
    add_index :audience_items, :slug, unique: true

    add_column :equipment_photos, :slug, :string
    add_index :equipment_photos, :slug, unique: true
  end
end
