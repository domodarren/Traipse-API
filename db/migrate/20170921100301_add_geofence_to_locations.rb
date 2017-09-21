class AddGeofenceToLocations < ActiveRecord::Migration
  def change
    add_column :locations, :geofence, :number, default: 0
  end
end
