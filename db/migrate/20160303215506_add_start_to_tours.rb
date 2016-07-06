class AddStartToTours < ActiveRecord::Migration
  def change
    add_column :tours, :start, :integer
  end
end
