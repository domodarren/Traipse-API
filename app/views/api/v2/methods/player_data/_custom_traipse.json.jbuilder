json.(custom_traipse, :id, :name, :description, :area_id, :user_id, :shared)
if !custom_traipse.challenge.nil?
  json.challenge do
    json.partial! 'api/v2/methods/custom_traipse/challenges', challenge: custom_traipse.challenge
  end
end

tmp = custom_traipse.locations.map(&:id)
json.locations do
  json.array! tmp
end
