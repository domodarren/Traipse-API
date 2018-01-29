class AddReadToPushNotificationInstances < ActiveRecord::Migration[5.1]
  def change
    add_column :push_notification_instances, :read, :boolean
  end
end
