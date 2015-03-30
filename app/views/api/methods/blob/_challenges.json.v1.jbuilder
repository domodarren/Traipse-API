json.(challenge, :id, :question, :solutions, :success_text, :difficulty)
json.hints challenge.hints.pluck(:id)