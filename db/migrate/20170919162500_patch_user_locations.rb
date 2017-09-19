class PatchUserLocations < ActiveRecord::Migration[5.1]

  def up
    execute <<-SQL
      INSERT INTO locations_users(location_id, user_id) 
      SELECT calc.location_id as location_id, calc.user_id as user_id
      FROM (
          SELECT DISTINCT CONCAT(an.user_id,'_', lc.location_id) AS unique_constraint, an.user_id AS user_id, lc.location_id AS location_id 
        FROM answers an 
        JOIN location_challenges lc on an.challenge_id=lc.challenge_id) as calc
      LEFT JOIN (
          SELECT DISTINCT CONCAT(lu.user_id,'_', lu.location_id) AS unique_constraint, lu.user_id AS user_id,lu.location_id AS location_id
        FROM locations_users lu) existing ON calc.unique_constraint=existing.unique_constraint
      WHERE existing.unique_constraint IS NULL
      ORDER BY calc.user_id ASC, calc.location_id ASC
    SQL
  end
  
  def down

  end
end
