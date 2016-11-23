class AddTwitterToTours < ActiveRecord::Migration
  def change
    add_column :tours, :twitter, :string
  end
end
