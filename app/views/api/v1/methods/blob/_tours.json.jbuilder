json.ignore_nil!
json.(tour, :id, :name, :duration, :description, :twitter, :approved, :disabled, :start)
if !tour.sponsor_name.blank?
  json.(tour, :sponsor_name, :sponsor_text, :sponsor_bg_color, :sponsor_text_color)
end
json.image tour.picture.url(:large)
if tour.sponsor_splash_picture?
  json.sponsor_splash_image tour.sponsor_splash_picture.url(:large)
end
if tour.sponsor_picture?
  json.sponsor_image tour.sponsor_picture.url(:large)
end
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
