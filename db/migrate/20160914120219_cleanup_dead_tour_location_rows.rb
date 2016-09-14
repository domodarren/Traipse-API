class CleanupDeadTourLocationRows < ActiveRecord::Migration
  def change
    execute "DELETE FROM tour_locations WHERE location_id NOT IN (SELECT id FROM locations);"
  end
end
