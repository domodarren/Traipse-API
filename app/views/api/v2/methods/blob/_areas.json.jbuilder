json.(area, :id, :name, :last_edit, :lat, :lng, :radius_miles, :intro_text, :url)
json.num_tours area.num_tours
if area[:num_active_tours]
  json.num_active_tours area.num_active_tours
end
if area[:num_user_tours]
  json.num_user_tours area.num_user_tours
end
if area[:num_user_locations]
  json.num_user_locations area.num_user_locations
end
json.num_custom_challenges area.num_custom_challenges
json.min_custom_traipse_locations area.min_custom_traipse_locations
json.intro_image mobile_url(area.intro_image.url(:large))
json.path "/api/v2/methods/blob?id=" + area.id.to_s + "&last_edit=" + area.last_edit.to_s