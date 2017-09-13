json.(area, :id, :name, :last_edit, :lat, :lng, :radius_miles)
json.num_tours area.num_tours
json.path "/api/v2/methods/blob?id=" + area.id.to_s + "&last_edit=" + area.last_edit.to_s