class AddLatLngToAreas < ActiveRecord::Migration
  def change
    add_column :areas, :lat, :float, index: true
    add_column :areas, :lng, :float, index: true
    add_column :areas, :radius_miles, :float
  end
end
