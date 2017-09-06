class AddRewardPointsToUserAreas < ActiveRecord::Migration[5.1]
  def change
    add_column :user_areas, :reward_points, :integer, default: 0
    add_column :user_areas, :reward_points_spent, :integer, default: 0
    
    add_column :locations, :reward_points, :integer, default: 0
    add_column :tours, :reward_points, :integer, default: 0
  end
end
