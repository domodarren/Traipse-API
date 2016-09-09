json.(tour, :id, :name, :duration, :description, :active, :start)
json.image tour.picture.url
json.locations tour.locations.pluck(:id)

if tour.area
  json.area tour.area.id
end

if tour.challenge
  json.challenge tour.challenge.id
end
