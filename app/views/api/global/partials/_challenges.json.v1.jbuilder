json.(challenge, :id, :question, :solutions)
json.hints challenge.hints.pluck(:id)