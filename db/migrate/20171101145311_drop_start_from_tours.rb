class DropStartFromTours < ActiveRecord::Migration[5.1]
  def change
    remove_column :tours, :start, :integer
  end
end
