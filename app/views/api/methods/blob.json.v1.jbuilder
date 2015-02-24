json.traipseData do
  json.tours @tours, partial: 'api/methods/partials/tours', as: :tour
  json.locations @locations, partial: 'api/methods/partials/locations', as: :location
  json.challenges @challenges, partial: 'api/methods/partials/challenges', as: :challenge
  json.hints @hints, partial: 'api/methods/partials/hints', as: :hint
end