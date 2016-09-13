class RemoveLocationIdFromTours < ActiveRecord::Migration
  def change
    remove_column :tours, :location_id, :integer
  end
end
