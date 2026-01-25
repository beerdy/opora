class CreateReviews < ActiveRecord::Migration[7.0]
  def change
    create_table :reviews do |t|
      t.string :author
      t.text :body
      t.boolean :published
      t.integer :sort_order

      t.timestamps
    end
  end
end
