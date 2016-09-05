class AddIndexToAnswers < ActiveRecord::Migration
  def change
    add_index :answers, :correct
    say "added index to answers"
  end
end
