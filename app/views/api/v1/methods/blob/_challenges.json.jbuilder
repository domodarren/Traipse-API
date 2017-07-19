json.(challenge, :id, :location_id, :question, :success_text, :difficulty)
json.solutions challenge.solutions_text
if challenge.hints.loaded?
  tmp = []
  challenge.hints.each { |hint| tmp.push(hint.id) }
  json.hints do
    json.array! tmp
  end
end