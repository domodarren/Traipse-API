json.myData do
  json.tours @tours.pluck(:id)
  json.hints @hints.pluck(:id)
  json.challenges @challenges.pluck(:id)
  json.points @points
end