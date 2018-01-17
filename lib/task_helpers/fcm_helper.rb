module FcmHelper
  def fcm_access_token
      #scope = 'https://www.googleapis.com/auth/firebase.messaging'
      #
      #authorizer = Google::Auth::ServiceAccountCredentials.make_creds(
      #  json_key_io: File.open(Rails.application.config.fcm[:cred_file_path]),
      #  scope: scope)
      #    
      #authorizer.fetch_access_token!
      Rails.application.config.fcm[:serverkey]
  end
    
  def send_notification(device_token, message_id, title, body)
    headers = {
      "Authorization" => "key=#{fcm_access_token}",
      "Content-Type" => "application/json"
    }

    params = {}
    params[:token] = device_token
    params[:name] = message_id
    params[:notification] = [title: title, body: body]
    params[:android] = [priority: "normal", restricted_package_name: Rails.application.config.fcm[:app_id]]
    params[:apns] = {:headers => ["apns-priority": 5, "apns-topic": Rails.application.config.fcm[:app_id]] }
    
    body = JSON.generate(params)
    
    response = HTTParty.post(Rails.application.config.fcm[:notification_url],
      :body => body,
      :headers => headers)
    
    puts response.success, response.body, response.code, response.message, response.headers.inspect
    response
    #if response.success?
    #  response
    #else
    #  raise response.response
    #end
  end

end
