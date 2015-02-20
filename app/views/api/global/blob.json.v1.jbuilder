json.traipseData do
  json.tours @tours, partial: 'api/global/partials/tours', as: :tour
  json.locations @locations, partial: 'api/global/partials/locations', as: :location
  json.challenges @challenges, partial: 'api/global/partials/challenges', as: :challenge
  json.hints @hints, partial: 'api/global/partials/hints', as: :hint
end