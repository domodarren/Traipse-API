class CreateAreaLocations < ActiveRecord::Migration[4.1]
  def change
    create_table :area_locations do |t|
      t.belongs_to :area, index: true
      t.belongs_to :location, index: true
      t.timestamps
    end
  end
end
