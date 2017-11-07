class CreatePushNotificationInstances < ActiveRecord::Migration[5.1]
  def change
    create_table :push_notification_instances do |t|
      t.references :push_notification, foreign_key: true
      t.references :user, foreign_key: true

      t.timestamps
    end
  end
end
