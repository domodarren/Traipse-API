json.(location, :id, :name, :description, :address, :lat, :lng, :difficulty)
json.image location.picture.url
json.challenges location.challenges.pluck(:id)