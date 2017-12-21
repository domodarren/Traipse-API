json.(hint, :id, :body)
#json.updated_at hint.updated_at.to_i
json.bonus hint.bonus?
if hint.image?
  json.image mobile_url(hint.image.url(:large))
end
if hint.audio?
  json.audio mobile_url(hint.audio.url())
end
if hint.youtube?
  json.youtube hint.youtube
end