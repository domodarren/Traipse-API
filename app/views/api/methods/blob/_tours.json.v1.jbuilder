json.(tour, :id, :name, :duration, :description, :active)
json.image tour.picture.url
json.locations tour.locations.pluck(:id)

if tour.challenge
  json.challenge tour.challenge.id
end
