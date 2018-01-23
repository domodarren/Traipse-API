require 'task_helpers/fcm_helper'
include FcmHelper
require 'pp'
  
namespace :push_notify do
  desc "Sends all due push notifications"
  task :send => :environment do 
    to_send = PushNotification.all.where("sendat <= ? AND pushedat is NULL AND disabled = false", DateTime.now).order(:sendat)

    now = DateTime.now
    
    tok_obj = fcm_access_token
    fcm_token = tok_obj["access_token"]
	#pp tok_obj
    #pp "token #{fcm_token}"
    
    #TODO: need to be setting a flag marking this as sent...
    to_send.each do |notification|
      active_users = User.joins(:answers =>{:challenge => {:location_challenges => {:location => :area_locations}}})
        .where("area_locations.area_id = ? AND answers.updated_at > ? AND users.device_token IS NOT NULL", notification.area_id, (now - notification.activity_threshold_days)).distinct
      
      notified = 0
      skipped = 0
      failed = 0
      
      active_users.each do |aUser|
        if aUser.device_token.blank?
          skipped += 1
        else
          instance = PushNotificationInstance.new({push_notification_id: notification.id, user_id: aUser.id, read: false})
          instance.save
          resp = send_notification(aUser.device_token, instance.id, notification.title, notification.body, fcm_token)
          if resp.code == 200
            notified += 1
          else
            failed += 1
          end
        end
      end    
        
      puts "Sent notification id: " + notification.id.to_s + ", title: " + notification.title + ", to " + notified.to_s + " users, skipped " + skipped.to_s + " users with no device token, failed " + failed.to_s
      
      notification.pushedat = now
      notification.save   
    end
  end
end

