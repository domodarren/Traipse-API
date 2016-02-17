class CreateAvailabilities < ActiveRecord::Migration
  def change
    create_table :availabilities do |t|
      t.integer :start_time
      t.integer :end_time
      t.integer :date

      t.timestamps
    end
  end
end
