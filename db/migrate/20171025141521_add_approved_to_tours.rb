class AddApprovedToTours < ActiveRecord::Migration[5.1]
  def up
    add_column :tours, :approved, :boolean, default: false
    execute <<-SQL
      UPDATE tours SET approved=true
    SQL
  end
  
  def down
    remove_column :tours, :approved, :boolean
  end
end
