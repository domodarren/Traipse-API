class AddGeofenceToLocations < ActiveRecord::Migration[5.1]
    def change
        add_column :locations, :geofence, :integer, default: 0
    end
end
