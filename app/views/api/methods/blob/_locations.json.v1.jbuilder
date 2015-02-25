json.(location, :id, :name, :description, :address, :lat, :lng, :difficulty)
json.image location.picture.url
json.tourId location.tour_id
json.challenges location.challenges.pluck(:id)