class CreatePushNotifications < ActiveRecord::Migration[5.1]
  def change
    create_table :push_notifications do |t|
      t.references :area, foreign_key: true
      t.string :title
      t.string :body
      t.string :url
      t.integer :activity_threshold_days
      t.boolean :disabled
      t.datetime :sendat

      t.timestamps
    end
    
    change_table :push_notifications do |t|
      t.attachment :image
    end
  end
end
