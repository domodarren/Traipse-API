json.prettify! if %w(1 yes true).include?(params["pretty"])

json.(@notification, :area_id, :title, :body, :url, :sendat, :pushedat)
if @notification.image?
  json.image mobile_url(@notification.image.url(:large))
end
json.instance_id @instance.id
json.notification_id @notification.id

