json.(tour, :id, :name, :duration, :description, :active, :start)
json.image tour.picture.url
if !tour.tour_locations.nil?
  tmp = []
  #tour.locations.each { |location| tmp.push(location.id) }
  tour.tour_locations.each { |tl| tmp.push(tl.location_id) }
  json.locations do
    json.array! tmp
  end
end

if tour.area_id
  json.area tour.area_id
end

if tour.challenge
  json.challenge tour.challenge.id
end
