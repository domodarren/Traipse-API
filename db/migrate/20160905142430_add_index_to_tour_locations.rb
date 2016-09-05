class AddIndexToTourLocations < ActiveRecord::Migration
  def change
    add_index :tour_locations, :tour_id
    add_index :tour_locations, :location_id
    say "added indexes to tour_locations"
  end
end
