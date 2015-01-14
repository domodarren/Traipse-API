class CreateChallenges < ActiveRecord::Migration
  def change
    create_table :challenges do |t|
      t.references :challengeable, polymorphic: true, index: true
      t.text :question
      t.string :solutions, array: true, default: []

      t.timestamps
    end
  end
end
