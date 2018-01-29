module FcmHelper

  
  def fcm_access_token
      scope = 'https://www.googleapis.com/auth/firebase.messaging'
      
      authorizer = Google::Auth::ServiceAccountCredentials.make_creds(
        json_key_io: File.open(Rails.application.config.fcm[:cred_file_path]),
        scope: scope)
          
      authorizer.fetch_access_token!
      #Rails.application.config.fcm[:serverkey]
  end
    
  def send_notification(device_token, message_id, title, body, fcm_token)
    data = {}
    data[:id] = message_id.to_s

    android = {}
    android[:priority] = "normal"
    android[:restricted_package_name] = Rails.application.config.fcm[:app_id]

    apns = {}
    apns_headers = {}
    apns_headers["apns-priority"] = "10"
    apns_headers["apns-topic"] = Rails.application.config.fcm[:app_id]
    apns_headers["apns-collapse-id"] = message_id.to_s
    apns[:headers] = apns_headers

    notification = {}
    notification[:title] = title
    notification[:body] = body

    android_notification = {}
    android_notification[:title] = title
    android_notification[:body] = body
    android_notification[:icon] = "ic_notification"
    android_notification[:color] = "#46b58a"
    android[:notification] = android_notification  #this overrides/adds fields specific to Android devs

    message = {}
    message[:token] = device_token
    message[:name] = message_id.to_s
    message[:data] = data
    message[:notification] = notification
    message[:android] = android
    message[:apns] = apns
    
    params = {}
    params[:validate_only] = false
    params[:message] = message

    json_body = JSON.generate(params)

    opts = {
      headers: {
        'Authorization' => "Bearer #{fcm_token}",
        'Content-Type' => 'application/json; UTF-8'
      }, 
      body: json_body
    }

    response = HTTParty.post(Rails.application.config.fcm[:notification_url], opts)
    
    puts response.body, response.code, response.message, response.headers.inspect
    response
    #if response.success?
    #  response
    #else
    #  raise response.response
    #end
  end

end
