class AddLastEditToAreas < ActiveRecord::Migration[4.1]
  def change
    add_column :areas, :last_edit, :integer, default: 0
  end
end
