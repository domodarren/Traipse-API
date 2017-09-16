class MigrateAreaLocations < ActiveRecord::Migration[4.2]

  def up
    #create_table :solutions do |s|
    #  s.references :challenges, index: true
    #  s.boolean :correct, default: true
    #  s.integer :order, default: 0
    #  s.string :text
    #  s.timestamps
    #end
    execute <<-SQL 
      INSERT INTO area_locations (area_id, location_id) 
      SELECT area_id, id as location_id
      FROM locations 
      ORDER BY id ASC;
    SQL
    
    remove_column :locations, :area_id
  end
  
  def down
    add_column :locations, :area_id, :integer, index: true 
    
    execute <<-SQL 
      UPDATE locations
      SET area_id=s.area_id
      FROM (SELECT area_id, location_id FROM area_locations) as s
      WHERE id=s.location_id;
    SQL
  end
end
