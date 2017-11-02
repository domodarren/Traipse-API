json.(geofenced_notification, :id, :title, :body, :url, :geofence, :disabled)
if geofenced_notification.start_date?
  json.start_date geofenced_notification.start.toUTCString()
end
if geofenced_notification.end_date?
  json.end_date geofenced_notification.end.toUTCString()
end
if geofenced_notification.image?
  json.image mobile_url(geofenced_notification.image.url(:large))
end