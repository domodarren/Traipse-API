json.(geofenced_notification, :id, :title, :body, :url, :geofence, :disabled)
if geofenced_notification.start?
  json.start_date geofenced_notification.start
end
if geofenced_notification.end?
  json.end_date geofenced_notification.end
end
if geofenced_notification.image?
  json.image mobile_url(geofenced_notification.image.url(:large))
end