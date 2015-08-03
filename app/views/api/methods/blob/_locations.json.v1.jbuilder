json.(location, :id, :name, :description, :address, :lat, :lng, :difficulty, :start, :twitter, :position)
json.image location.picture.url
json.tourId location.tour_id

if location.tour
  json.active location.tour.active
end

json.challenges location.challenges.pluck(:id)