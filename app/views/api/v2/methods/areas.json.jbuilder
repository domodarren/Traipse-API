json.prettify! if %w(1 yes true).include?(params["pretty"])

json.areas do
  if @near_areas && @near_areas.length > 0
    json.near @near_areas, partial: 'api/v2/methods/blob/areas', as: :area
  end
  if @all_areas && @all_areas.length > 0
    json.all @all_areas, partial: 'api/v2/methods/blob/areas', as: :area
  end
  if @requested && @requested.length > 0
    json.requested @requested, partial: 'api/v2/methods/blob/areas', as: :area
  end
end