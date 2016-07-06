json.traipseData do
  json.tours @tours, partial: 'api/methods/blob/tours', as: :tour
  json.locations @locations, partial: 'api/methods/blob/locations', as: :location
  json.challenges @challenges, partial: 'api/methods/blob/challenges', as: :challenge
  json.hints @hints, partial: 'api/methods/blob/hints', as: :hint
  json.areas @areas, partial: 'api/methods/blob/areas', as: :area
end