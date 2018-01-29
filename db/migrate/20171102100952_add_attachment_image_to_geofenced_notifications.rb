class AddAttachmentImageToGeofencedNotifications < ActiveRecord::Migration[5.1]
  def self.up
    change_table :geofenced_notifications do |t|
      t.attachment :image
    end
  end

  def self.down
    remove_attachment :geofenced_notifications, :image
  end
end
