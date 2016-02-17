class CreateAvailabilities < ActiveRecord::Migration
  def change
    create_table :availabilities do |t|
      t.time :start_time
      t.time :end_time
      t.integer :week_day
      t.integer :location_id

      t.timestamps
    end
  end
end
