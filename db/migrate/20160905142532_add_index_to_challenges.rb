class AddIndexToChallenges < ActiveRecord::Migration
  def change
    add_index :challenges, :tour_id
    add_index :challenges, :location_id
    say "added indexes to challenges"
  end
end
