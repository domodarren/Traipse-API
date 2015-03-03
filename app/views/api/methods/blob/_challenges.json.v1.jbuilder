json.(challenge, :id, :question, :solutions, :success_text)
json.hints challenge.hints.pluck(:id)