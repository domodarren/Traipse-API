class MigrateActiveTours < ActiveRecord::Migration[5.1]
  def up
    execute <<-SQL
      UPDATE tours SET disabled=true WHERE active=false
    SQL
    remove_column :tours, :active, :boolean
  end
  
  def down
    add_column :tours, :active, :boolean, default: true
    execute <<-SQL
      UPDATE tours SET active=false WHERE disabled=true
    SQL
  end
end
