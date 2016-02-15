class CreateLocations < ActiveRecord::Migration
  def change
    create_table :locations do |t|
      t.float :lat
      t.float :lng
      t.string :address
      t.string :name
      t.text :description
      t.text :notes
      t.integer :difficulty
      t.references :tour, index: true
      t.references :area

      t.integer :user_id
      t.boolean :approved, default: false

      t.timestamps
    end
  end
end
