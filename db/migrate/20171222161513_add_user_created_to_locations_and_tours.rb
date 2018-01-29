class AddUserCreatedToLocationsAndTours < ActiveRecord::Migration[5.1]
  def change
    add_column :locations, :user_created, :boolean, default: false, null: false
    add_column :tours, :user_created, :boolean, default: false, null: false
  end
end
