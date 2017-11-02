json.(geofenced_notification, :id, :location_id, :area_id, :geofence)
json.lat geofenced_notification.location.lat
json.lng geofenced_notification.location.lng
if geofenced_notification.start?
  json.start_date geofenced_notification.start.strftime("%FT%RZ")
end
if geofenced_notification.end?
  json.end_date geofenced_notification.end.strftime("%FT%RZ")
end
json.disabled geofenced_notification.disabled
json.(geofenced_notification, :title, :body, :url)
if geofenced_notification.image?
  json.image mobile_url(geofenced_notification.image.url(:large))
end