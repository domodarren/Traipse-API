class AddApprovedToAreaLocations < ActiveRecord::Migration[5.1]
  def up
    add_column :area_locations, :approved, :boolean, default: false
    execute <<-SQL
      UPDATE area_locations AS al SET approved=true FROM locations AS l WHERE al.location_id=l.id AND l.approved=true
    SQL
    remove_column :locations, :approved, :boolean
  end
  
  def down
    add_column :locations, :approved, :boolean, default: false
    execute <<-SQL
      UPDATE locations AS l SET approved=true FROM area_locations AS al WHERE al.location_id=l.id AND al.approved=true
    SQL
    remove_column :area_locations, :approved, :boolean
  end
end