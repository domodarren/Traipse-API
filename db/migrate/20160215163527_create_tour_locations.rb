class CreateTourLocations < ActiveRecord::Migration
  def change
    create_table :tour_locations do |t|
      t.integer :tour_id
      t.integer :location_id

      t.timestamps
    end
  end
end
