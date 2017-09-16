class MigrateSolutions < ActiveRecord::Migration[4.1]

  def up
    #create_table :solutions do |s|
    #  s.references :challenges, index: true
    #  s.boolean :correct, default: true
    #  s.integer :order, default: 0
    #  s.string :text
    #  s.timestamps
    #end
    execute <<-SQL 
      INSERT INTO solutions (challenge_id, correct, text, created_at, updated_at) 
      SELECT id AS challenge_id, true as correct, TRIM(UNNEST(solutions)) AS text, created_at, updated_at 
      FROM challenges 
      ORDER BY id ASC;
    SQL
    
    remove_column :challenges, :solutions
  end
  
  def down
    add_column :challenges, :solutions, :string, array: true, default: []
    
    execute <<-SQL 
      UPDATE challenges
      SET solutions=s.text, updated_at=s.updated_at
      FROM (SELECT challenge_id AS c_id, array_agg(text) AS text, MAX(updated_at) as updated_at FROM solutions GROUP BY challenge_id) as s
      WHERE challenges.id=s.c_id;
    SQL
  end
end
