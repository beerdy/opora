class CreateAudienceItems < ActiveRecord::Migration[7.0]
  def change
    create_table :audience_items do |t|
      t.string :title
      t.text :description
      t.boolean :published, default: true
      t.integer :sort_order

      t.timestamps
    end
  end
end
