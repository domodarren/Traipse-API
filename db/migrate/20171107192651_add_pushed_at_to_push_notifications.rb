class AddPushedAtToPushNotifications < ActiveRecord::Migration[5.1]
  def change
    add_column :push_notifications, :pushedat, :datetime, index: true
  end
end
