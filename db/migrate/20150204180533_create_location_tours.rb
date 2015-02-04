class CreateLocationTours < ActiveRecord::Migration
  def change
    create_table :location_tours do |t|
      t.references :tour, index: true
      t.references :location, index: true

      t.timestamps
    end
  end
end
