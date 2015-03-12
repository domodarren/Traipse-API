json.(location, :id, :name, :description, :address, :lat, :lng, :difficulty, :start)
json.image location.picture.url
json.tourId location.tour_id
json.challenges location.challenges.pluck(:id)