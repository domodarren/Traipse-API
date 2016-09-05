class AddIndexToTours < ActiveRecord::Migration
  def change
    add_index :tours, :active
    say "added index to tours"
  end
end
