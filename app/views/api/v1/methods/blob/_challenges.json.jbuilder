json.(challenge, :id, :question, :success_text, :difficulty)
if challenge.location_challenges && challenge.location_challenges.size > 0
  json.location_id challenge.location_challenges[0].location_id
end

json.solutions challenge.solutions_text
if challenge.hints.loaded?
  tmp = []
  challenge.hints.each { |hint| tmp.push(hint.id) }
  json.hints do
    json.array! tmp
  end
end