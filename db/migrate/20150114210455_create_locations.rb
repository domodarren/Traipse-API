class CreateLocations < ActiveRecord::Migration
  def change
    create_table :locations do |t|
      t.references :tour, index: true
      t.float :lat
      t.float :long
      t.string :address
      t.string :name
      t.text :description
      t.text :notes

      t.timestamps
    end
  end
end
