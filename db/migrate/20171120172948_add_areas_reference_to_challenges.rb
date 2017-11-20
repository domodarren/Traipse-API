class AddAreasReferenceToChallenges < ActiveRecord::Migration[5.1]
  def change
    add_reference :challenges, :area, foreign_key: true
  end
end
