json.(link_challenge.challenge, :id, :challenge_type, :question, :success_text, :difficulty)
if link_challenge.challenge.interior?
  json.interior link_challenge.challenge.interior
end
json.solutions link_challenge.challenge.solutions, partial: 'api/v2/methods/blob/solutions', as: :solution
json.hints link_challenge.challenge.hints, partial: 'api/v2/methods/blob/hints', as: :hint
if link_challenge.challenge.image?
  json.image mobile_url(link_challenge.challenge.image.url(:large))
end
if link_challenge.challenge.audio?
  json.image mobile_url(link_challenge.challenge.audio.url())
end
if link_challenge.challenge.vimeo?
  json.vimeo link_challenge.challenge.vimeo
end
if link_challenge.attributes['primary']
  json.primary link_challenge.primary
end
if link_challenge.attributes['tour_id'] && link_challenge.attributes['location_id']
  json.tour_id link_challenge.tour_id
end
if !link_challenge.challenge.disabled
  json.disabled link_challenge.challenge.disabled?
end
if !link_challenge.challenge.challenge_categories.nil?
  tmp = link_challenge.challenge.challenge_categories(&:categories_id)
  json.categories do
    json.array! tmp
  end
end