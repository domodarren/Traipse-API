json.(area, :id, :name, :last_edit)
json.path "/api/v2/methods/blob?id=" + area.id.to_s + "&last_edit=" + area.last_edit.to_s