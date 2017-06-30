class AddDisabledToLocations < ActiveRecord::Migration
  def self.up
    add_column :locations, :disabled, :boolean, null: false, default: false
    add_index :locations, :disabled
  end

  def self.down
    remove_column :locations, :disabled
  end
end
