class MigrateChallenges < ActiveRecord::Migration[5.1]

  def up
    
    execute <<-SQL
      INSERT INTO location_challenges (location_id, challenge_id, "primary", created_at, updated_at)
      SELECT location_id, id as challenge_id, TRUE as "primary", created_at, NOW()
      FROM challenges
      WHERE location_id IS NOT NULL
      ORDER BY id ASC;
    SQL
  
    remove_column :challenges, :location_id
    
    execute <<-SQL
      INSERT INTO tour_challenges (tour_id, challenge_id, created_at, updated_at)
      SELECT tour_id, id as challenge_id, created_at, NOW()
      FROM challenges
      WHERE tour_id IS NOT NULL
      ORDER BY id ASC;
    SQL
  
    remove_column :challenges, :tour_id
  end
  
  def down
    #locations
    add_column :challenges, :location_id, :integer, index: true 
    
    execute <<-SQL 
      UPDATE challenges
      SET location_id=s.location_id
      FROM (SELECT challenge_id, location_id FROM location_challenges) as s
      WHERE id=s.challenge_id AND s.primary=TRUE;
    SQL
    
    #tours
    add_column :challenges, :tour_id, :integer, index: true 
    
    execute <<-SQL 
      UPDATE challenges
      SET tour_id=s.tour_id
      FROM (SELECT challenge_id, tour_id FROM tour_challenges) as s
      WHERE id=s.challenge_id;
    SQL
    
  end
end
