class AddMaxLinkToSettings < ActiveRecord::Migration[7.0]
  def change
    add_column :settings, :max_link, :string
  end
end
