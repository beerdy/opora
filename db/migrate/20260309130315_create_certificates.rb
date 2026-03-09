class CreateCertificates < ActiveRecord::Migration[7.0]
  def change
    create_table :certificates do |t|
      t.string :title
      t.string :slug
      t.boolean :published
      t.integer :sort_order

      t.timestamps
    end
  end
end
