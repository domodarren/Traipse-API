class CreateUserAreas < ActiveRecord::Migration
  def change
    create_table :user_areas do |t|
      t.belongs_to :user, index: true
      t.belongs_to :area, index: true
      t.integer :points
      t.timestamps
    end
  end
end
