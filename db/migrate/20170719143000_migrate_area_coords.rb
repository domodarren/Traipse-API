class MigrateAreaCoords < ActiveRecord::Migration[4.2]

  def up
    #create_table :solutions do |s|
    #  s.references :challenges, index: true
    #  s.boolean :correct, default: true
    #  s.integer :order, default: 0
    #  s.string :text
    #  s.timestamps
    #end
    execute <<-SQL 
      UPDATE areas SET lat=l.lat, lng=l.lng, radius_miles=3
      FROM (
        SELECT avg(loc.lat) as lat, avg(loc.lng) as lng, al.area_id as area_id
        FROM area_locations al
        JOIN locations loc ON al.location_id=loc.id
        GROUP BY al.area_id) as l
      WHERE l.area_id=id
    SQL
  end
  
  def down
    
  end
end
