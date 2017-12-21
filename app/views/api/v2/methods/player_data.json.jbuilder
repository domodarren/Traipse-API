json.prettify! if %w(1 yes true).include?(params["pretty"])

json.myData do
  json.tours @tours.pluck(:id)
  json.locations @locations.pluck(:id)
  json.hints @hints.pluck(:id)
  json.challenges @challenges.pluck(:id)
  json.points @points
  json.user_areas @user_areas, partial: 'api/v2/methods/player_data/user_area', as: :user_area
  json.custom_traipses @custom_traipses, partial: 'api/v2/methods/player_data/custom_traipse', as: :custom_traipse
  json.leaderboard_positions @leaderboard_positions
end