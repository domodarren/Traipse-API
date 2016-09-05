class AddIndexToAvailabilities < ActiveRecord::Migration
  def change
    add_index :availabilities, :location_id
    say "added index to Availabilities"
  end
end
