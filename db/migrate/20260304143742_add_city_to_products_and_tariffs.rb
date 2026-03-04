class AddCityToProductsAndTariffs < ActiveRecord::Migration[7.0]
  def change
    add_column :products, :city, :string
    add_column :tariffs, :city, :string

    add_index :products, :city
    add_index :tariffs, :city
  end
end
