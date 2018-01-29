json.(challenge, :id, :challenge_type, :question, :success_text, :difficulty)
if challenge.interior?
  json.interior challenge.interior
end
json.solutions challenge.solutions, partial: 'api/v2/methods/blob/solutions', as: :solution
json.hints challenge.hints, partial: 'api/v2/methods/blob/hints', as: :hint
if challenge.image?
  json.image mobile_url(challenge.image.url(:large))
end
if challenge.audio?
  json.image mobile_url(challenge.audio.url())
end
if challenge.youtube?
  json.youtube challenge.youtube
end
if !challenge.disabled
  json.disabled challenge.disabled?
end
if !challenge.challenge_categories.nil?
  tmp = challenge.categories.map(&:id)
  json.categories do
    json.array! tmp
  end
end