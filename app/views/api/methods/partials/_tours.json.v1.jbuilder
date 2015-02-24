json.(tour, :id, :name, :duration, :description)
json.image tour.picture.url
json.locations tour.locations.pluck(:id)
json.challenge tour.challenges.bonus.first.id