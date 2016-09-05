class AddIndexesToLocations < ActiveRecord::Migration
  def change
    add_index :locations, :lat
    add_index :locations, :lng
    add_index :locations, :approved
    add_index :locations, :start
    add_index :locations, :area_id
    add_index :locations, :user_id
    say "added indexes to locations"
  end
end
