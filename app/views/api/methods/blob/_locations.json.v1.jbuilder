json.(location, :id, :name, :description, :address, :lat, :lng, :difficulty, :start, :twitter, :position)
json.image location.picture.url
json.completed_image location.completed_picture.url

if location.tours.loaded?
  tmp = []
  location.tours.each { |tour| tmp.push(tour.id) }
  json.tours do
    json.array! tmp
  end
end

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
else
  json.user_created false
end

if location.challenges.loaded?
  tmp = []
  location.challenges.each { |challenge| tmp.push(challenge.id) }
  json.challenges do
    json.array! tmp
  end
end
