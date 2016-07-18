json.(challenge, :id, :location_id, :question, :solutions, :success_text, :difficulty)
if challenge.hints.loaded?
  tmp = []
  challenge.hints.each { |hint| tmp.push(hint.id) }
  json.hints do
    json.array! tmp
  end
end