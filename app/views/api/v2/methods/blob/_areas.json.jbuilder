json.(area, :id, :name, :last_edit, :lat, :lng, :radius_miles, :intro_text, :url)
json.num_tours area.num_tours
json.intro_image mobile_url(area.intro_image.url(:large))
json.path "/api/v2/methods/blob?id=" + area.id.to_s + "&last_edit=" + area.last_edit.to_s