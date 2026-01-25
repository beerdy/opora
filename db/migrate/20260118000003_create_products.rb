class CreateProducts < ActiveRecord::Migration[7.0]
  def change
    create_table :products do |t|
      t.string :name
      t.string :model
      t.integer :price_cents
      t.text :short_description
      t.boolean :published, default: false
      t.integer :sort_order
      t.timestamps
    end
  end
end
