class CreateCustomTraipseLocations < ActiveRecord::Migration[5.1]
  def change
    create_table :custom_traipse_locations do |t|
      t.references :custom_traipse, foreign_key: true
      t.references :location, foreign_key: true
      t.integer :order

      t.timestamps
    end
  end
end
