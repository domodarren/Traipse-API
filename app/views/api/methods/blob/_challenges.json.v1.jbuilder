json.(challenge, :id, :location_id, :question, :solutions, :success_text, :difficulty)
json.hints challenge.hints.pluck(:id)