class AddStartToLocations < ActiveRecord::Migration
  def change
    add_column :locations, :start, :boolean, default: false
  end
end
