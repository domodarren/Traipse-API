class CreateLocationChallengesTourChallenges < ActiveRecord::Migration[5.1]

  def up
    #locations
    create_table :location_challenges do |t|
      t.belongs_to :location, index: true
      t.belongs_to :challenge, index: true
      t.belongs_to :tour, optional: true
      t.boolean :primary, null: false, default: false
      t.timestamps
    end
    
    #tours
    create_table :tour_challenges do |t2|
      t2.belongs_to :tour, index: true
      t2.belongs_to :challenge, index: true
      t2.timestamps
    end
    
  end
  
  def down
    drop_table :location_challenges
    drop_table :tour_challenges
  end
end
