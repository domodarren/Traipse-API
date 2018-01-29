json.prettify! if %w(1 yes true).include?(params["pretty"])

json.myData do
  json.name @user.name
  json.email @user.email
  json.last_sign_in_at @user.last_sign_in_at
  json.current_sign_in_at @user.current_sign_in_at
  if @user.traipse_admin
    json.traipse_admin @user.traipse_admin
  end
  json.tours @tours.pluck(:id)
  json.locations @locations.pluck(:id)
  json.hints @hints.pluck(:id)
  json.challenges @challenges.pluck(:id)
  json.points @points
  json.user_areas @user_areas, partial: 'api/v2/methods/player_data/user_area', as: :user_area
  json.custom_traipses @custom_traipses, partial: 'api/v2/methods/player_data/custom_traipse', as: :custom_traipse
  json.leaderboard_positions @leaderboard_positions
  if @area_admins.any?
    json.administrated_areas @area_admins
  end
end