class AddPositionToLocation < ActiveRecord::Migration
  def change
    add_column :locations, :position, :integer
    add_column :locations, :twitter, :string
  end
end
