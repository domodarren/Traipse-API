class AddDisabledToTours < ActiveRecord::Migration[5.1]
  def change
    add_column :tours, :disabled, :boolean, default: false
  end
end
