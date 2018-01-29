class AddInteriorToChallenge < ActiveRecord::Migration[5.1]
  def change
    add_column :challenges, :interior, :boolean
    add_index :challenges, :interior
  end
end
