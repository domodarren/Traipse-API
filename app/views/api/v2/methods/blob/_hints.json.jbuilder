json.(hint, :id, :body)
#json.updated_at hint.updated_at.to_i
json.bonus hint.bonus?
if hint.image?
  json.image mobile_url(hint.image.url(:large))
end