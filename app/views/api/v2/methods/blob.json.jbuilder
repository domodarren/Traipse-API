json.prettify! if %w(1 yes true).include?(params["pretty"])

json.traipseData do
  json.(@area, :id, :name, :last_edit)
  json.tours @tours, partial: 'api/v2/methods/blob/tours', as: :tour
  json.locations @locations, partial: 'api/v2/methods/blob/locations', as: :location
  json.geofenced_notifications @geofenced_notifications, partial: 'api/v2/methods/blob/geofenced_notification', as: :geofenced_notification
  json.categories @categories, partial: 'api/v2/methods/blob/categories', as: :category
end