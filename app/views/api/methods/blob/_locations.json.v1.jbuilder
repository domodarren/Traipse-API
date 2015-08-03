json.(location, :id, :name, :description, :address, :lat, :lng, :difficulty, :start, :twitter, :position)
json.image location.picture.url
json.tourId location.tour_id
json.active location.tour.active
json.challenges location.challenges.pluck(:id)