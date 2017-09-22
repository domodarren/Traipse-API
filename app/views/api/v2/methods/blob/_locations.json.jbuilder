json.(location, :id, :name, :description, :address, :lat, :lng, :difficulty, :start, :twitter, :position, :reward_points, :geofence)
json.image mobile_url(location.picture.url(:large))
json.completed_image mobile_url(location.completed_picture.url(:large))
json.approved location.approved?

#if location.tours.loaded?
  #tmp = []
  #location.tours.each { |tour| tmp.push(tour.id) }
  tmp = location.tour_locations.map(&:tour_id)
  json.tours do
    json.array! tmp
  end
#end

#if location.area_locations.any?
  tmp2 = location.area_locations.map(&:area_id)
  json.areas do
    json.array! tmp2
  end
#end


#if location.user_id && !User.find(location.user_id).admin
#  json.user_created true
#else
#  json.user_created false
#end

#if location.location_challenges
  json.challenges location.location_challenges, partial: 'api/v2/methods/blob/challenges', as: :link_challenge
#end

if location.availabilities.loaded? && location.availabilities.length > 0
  tmp = []
  location.availabilities.each{ |avail| tmp.push([Availability.week_days[avail.week_day], avail.start_time.to_formatted_s(:time), avail.end_time.to_formatted_s(:time)]) }
  
  tmp = tmp.sort_by{ |a| [a[0], a[1], a[2]]} 
  
  json.availability do
    json.array! tmp
  end
end

if location.gallery_images.loaded? && location.gallery_images.length > 0
  tmp = []
  location.gallery_images.each{ |gimage| tmp.push(mobile_url(gimage.url(:large))) }
  
  json.gallery_images do
    json.array! tmp
  end
end

if !location.approved
  json.approved location.approved?
end
if !location.disabled
  json.disabled location.disabled?
end

