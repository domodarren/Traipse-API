json.(challenge, :id, :challenge_type, :location_id, :question, :success_text, :difficulty)
json.solutions challenge.solutions, partial: 'api/v2/methods/blob/solutions', as: :solution
json.hints challenge.hints, partial: 'api/v2/methods/blob/hints', as: :hint
if challenge.image?
  json.image challenge.image.url(:large)
end
