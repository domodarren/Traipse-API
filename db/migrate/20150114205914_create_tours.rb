class CreateTours < ActiveRecord::Migration
  def change
    create_table :tours do |t|
      t.string :name
      t.text :description
      t.float :duration
      t.references :locations, index: true
      t.references :area

      t.timestamps
    end
  end
end
