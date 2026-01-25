class CreateTariffs < ActiveRecord::Migration[7.0]
  def change
    create_table :tariffs do |t|
      t.string :name
      t.integer :price_cents
      t.integer :sort_order
      t.text :description
      t.text :features

      t.timestamps
    end
  end
end
