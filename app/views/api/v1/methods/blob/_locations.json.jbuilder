json.(location, :id, :name, :description, :address, :lat, :lng, :difficulty, :start, :twitter, :position)
json.image location.picture.url
json.completed_image location.completed_picture.url

if location.tours.loaded?
  #tmp = []
  #location.tours.each { |tour| tmp.push(tour.id) }
  tmp = location.tours.map(&:id)
  json.tours do
    json.array! tmp
  end
end

if location.areas[0]
  json.area location.areas[0].id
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
  #tmp = []
  #location.challenges.each { |challenge| tmp.push(challenge.id) }
  tmp = location.challenges.map(&:id)
  json.challenges do
    json.array! tmp
  end
end

if location.availabilities.loaded? && location.availabilities.length > 0
  tmp = []
  location.availabilities.each{ |avail| tmp.push([Availability.week_days[avail.week_day], avail.start_time.to_formatted_s(:time), avail.end_time.to_formatted_s(:time)]) }
  
  tmp = tmp.sort_by{ |a| [a[0], a[1], a[2]]} 
  
  json.availability do
    json.array! tmp
  end
end

