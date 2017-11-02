class RemoveStartFromLocations < ActiveRecord::Migration[5.1]
  def change
    remove_column :locations, :start, :boolean
  end
end
