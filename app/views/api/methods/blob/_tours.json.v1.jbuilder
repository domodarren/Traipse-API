json.(tour, :id, :name, :duration, :description, :twitter, :active, :start)
json.image tour.picture.url
if !tour.tour_locations.nil?
  #tmp = []
  #tour.locations.each { |location| tmp.push(location.id) }
  #tour.tour_locations.each { |tl| tmp.push(tl.location_id) }
  tmp = tour.tour_locations.map(&:location_id)
  
  json.locations do
    json.array! tmp
  end
end

if tour.area
  json.area tour.area.id
end

if tour.challenge
  json.challenge tour.challenge.id
end
