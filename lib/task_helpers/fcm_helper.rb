module FcmHelper
  require 'pp'
  
  def fcm_access_token
      scope = 'https://www.googleapis.com/auth/firebase.messaging'
      
      authorizer = Google::Auth::ServiceAccountCredentials.make_creds(
        json_key_io: File.open(Rails.application.config.fcm[:cred_file_path]),
        scope: scope)
          
      authorizer.fetch_access_token!
      #Rails.application.config.fcm[:serverkey]
  end
    
  def send_notification(device_token, message_id, title, body)
    

    params = {}
    params[:token] = device_token
    params[:name] = message_id
    params[:notification] = [title: title, body: body]
    params[:android] = [priority: "normal", restricted_package_name: Rails.application.config.fcm[:app_id]]
    params[:apns] = {:headers => ["apns-priority": 5, "apns-topic": Rails.application.config.fcm[:app_id]] }
    
    json_body = JSON.generate(params)
    
    fcm_token = fcm_access_token
    puts 'FCM token: '
    pp fcm_token
    
    opts = {
      headers: {
        'Authorization' => "key=#{fcm_access_token}",
        'Content-Type' => 'application/json'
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
