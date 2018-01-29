class PushNotificationInstance < ApplicationRecord
  belongs_to :push_notification
  belongs_to :user
  
  validates_associated :push_notification, :user
end
