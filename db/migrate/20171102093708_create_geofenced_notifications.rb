class CreateGeofencedNotifications < ActiveRecord::Migration[5.1]
  def change
    create_table :geofenced_notifications do |t|
      t.references :area, foreign_key: true
      t.references :location, foreign_key: true
      t.string :title
      t.string :body
      t.string :url
      t.integer :geofence, default: 75, null: false
      t.boolean :disabled, default: false
      t.datetime :start
      t.datetime :end

      t.timestamps
    end
  end
end
