class CreateChallenges < ActiveRecord::Migration
  def change
    create_table :challenges do |t|
      t.references :tour
      t.references :location
      t.text :question
      t.string :solutions, array: true, default: []

      t.timestamps
    end
  end
end
