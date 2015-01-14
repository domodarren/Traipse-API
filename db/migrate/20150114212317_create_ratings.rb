class CreateRatings < ActiveRecord::Migration
  def change
    create_table :ratings do |t|
      t.references :rateable, polymorphic: true, index: true
      t.references :user, index: true
      t.integer :stars

      t.timestamps
    end
  end
end
