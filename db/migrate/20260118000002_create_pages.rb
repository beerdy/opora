class CreatePages < ActiveRecord::Migration[7.0]
  def change
    create_table :pages do |t|
      t.string :slug, null: false
      t.string :title
      t.boolean :published, default: false
      t.string :meta_title
      t.string :meta_description
      t.timestamps
    end
    add_index :pages, :slug, unique: true
  end
end
