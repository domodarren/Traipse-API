class ChangeChallengeDifficultyDefault < ActiveRecord::Migration[5.1]
  def change
      change_column :challenges, :difficulty, :integer, :default => 1, :null => false
  end
end
