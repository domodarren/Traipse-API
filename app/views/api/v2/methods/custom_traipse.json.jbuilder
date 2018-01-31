json.prettify! if %w(1 yes true).include?(params["pretty"])
json.success true
json.custom_traipse do
  json.(@custom_traipse, :id, :name, :description, :area_id, :user_id, :shared)
  json.challenge do
    json.partial! 'api/v2/methods/custom_traipse/challenges', challenge: @the_challenge
  end
  
  tmp = @custom_traipse.locations.map(&:id)
  json.locations do
    json.array! tmp
  end
end
