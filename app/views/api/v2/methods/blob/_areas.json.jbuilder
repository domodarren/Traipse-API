json.(area, :id, :name, :last_edit)
json.num_tours area.tours.size
json.path "/api/v2/methods/blob?id=" + area.id.to_s + "&last_edit=" + area.last_edit.to_s