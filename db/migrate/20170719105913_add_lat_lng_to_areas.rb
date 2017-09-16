class AddLatLngToAreas < ActiveRecord::Migration[4.2]
  def change
    add_column :areas, :lat, :float, index: true
    add_column :areas, :lng, :float, index: true
    add_column :areas, :radius_miles, :float
  end
end
