module FcmHelper

  def fcm_access_token
      scope = 'https://www.googleapis.com/auth/firebase.messaging'

      authorizer = Google::Auth::ServiceAccountCredentials.make_creds(
        json_key_io: File.open('config/traipse-production-firebase-adminsdk-gk0gv-0cdc1fb8ad.json'),
        scope: scope)
          
      authorizer.fetch_access_token!
  end
    
  def send_notification(headers = {},params = {},notification, device_token)
    #this is our header we will place our server api key
    headers.merge!({"Authorization" => "key=#{fcm_access_token}", "Content-Type" => "application/json"})

    params = notification_params(notification, device_token)
    body = JSON.generate(params)
    HTTParty.post(config.fcm.notification_url,
      :body => body,
      :headers => headers)
       
  end

  def notification_params(device_token, message_id, title, body)
    params = {}
    params[:token] = device_token
    params[:name] = message_id
    params[:notification] = [title: title, body: body]
    
    params[:android] = [priority: "normal", restricted_package_name: "co.traipse.app"]
    params[:apns] = {:headers => ["apns-priority": 5, "apns-topic": "co.traipse.app"] }
    
    #params[:data] = data
    params
  end
    
end