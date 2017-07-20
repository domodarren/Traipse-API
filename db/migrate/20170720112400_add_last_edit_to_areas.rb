class AddLastEditToAreas < ActiveRecord::Migration
  def change
    add_column :areas, :last_edit, :integer, default: 0
  end
end
