class AddIndexToHints < ActiveRecord::Migration
  def change
    add_index :hints, :bonus
    say "added index to hints"
  end
end
