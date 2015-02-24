json.traipseData do
  json.tours @tours, partial: 'api/api/partials/tours', as: :tour
  json.locations @locations, partial: 'api/api/partials/locations', as: :location
  json.challenges @challenges, partial: 'api/api/partials/challenges', as: :challenge
  json.hints @hints, partial: 'api/api/partials/hints', as: :hint
end