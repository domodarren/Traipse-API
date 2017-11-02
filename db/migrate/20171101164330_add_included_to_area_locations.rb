class AddIncludedToAreaLocations < ActiveRecord::Migration[5.1]
  def change
    add_column :area_locations, :included, :boolean, default: true
  end
end
