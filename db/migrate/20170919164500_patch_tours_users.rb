class PatchToursUsers < ActiveRecord::Migration[5.1]

  def up
    execute <<-SQL
      INSERT INTO tours_users(tour_id, user_id)
      SELECT calc.tour_id as tour_id, calc.user_id as user_id
      FROM (
          SELECT DISTINCT CONCAT(an.user_id,'_', tc.tour_id) AS unique_constraint, an.user_id AS user_id, tc.tour_id AS tour_id 
        FROM answers an 
        JOIN tour_challenges tc on an.challenge_id=tc.challenge_id) as calc
      LEFT JOIN (
          SELECT DISTINCT CONCAT(tu.user_id,'_', tu.tour_id) AS unique_constraint, tu.user_id AS user_id,tu.tour_id AS tour_id
        FROM tours_users tu) existing ON calc.unique_constraint=existing.unique_constraint
      WHERE existing.unique_constraint IS NULL
      ORDER BY calc.user_id ASC, calc.location_id ASC
    SQL
  end
  
  def down

  end
end
