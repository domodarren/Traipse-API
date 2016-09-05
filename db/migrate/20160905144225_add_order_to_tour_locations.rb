class AddOrderToTourLocations < ActiveRecord::Migration
  def change
    add_column :tour_locations, :order, :integer, default: 99999
  end
end
