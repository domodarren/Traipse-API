json.(location, :id, :name, :description, :address, :lat, :lng, :difficulty, :start, :twitter, :position)
json.image location.picture.url
json.completed_image location.completed_picture.url
json.tours location.tours.pluck(:id)

if location.area
  json.area location.area.id
end

# json.tourId location.tour_id
#
# if location.tours.any?
#   json.active location.tour.active
# end

if location.user_id && !User.find(location.user_id).admin
  json.user_created true
end

json.challenges location.challenges.pluck(:id)
