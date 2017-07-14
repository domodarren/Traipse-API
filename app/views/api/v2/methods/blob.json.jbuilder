json.traipseData do
  json.tours @tours, partial: 'api/v2/methods/blob/tours', as: :tour
  json.locations @locations, partial: 'api/v2/methods/blob/locations', as: :location
  json.challenges @challenges, partial: 'api/v2/methods/blob/challenges', as: :challenge
  json.hints @hints, partial: 'api/v2/methods/blob/hints', as: :hint
  json.areas @areas, partial: 'api/v2/methods/blob/areas', as: :area
end