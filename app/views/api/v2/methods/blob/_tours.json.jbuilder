json.ignore_nil!
json.(tour, :id, :name, :duration, :description, :twitter, :active, :start, :reward_points)
if !tour.sponsor_name.blank?
  json.(tour, :sponsor_name, :sponsor_text, :sponsor_bg_color, :sponsor_text_color)
end
json.image tour.picture.url(:large)
if tour.sponsor_splash_picture?
  json.sponsor_splash_image tour.sponsor_splash_picture.url(:large)
end
if tour.sponsor_picture?
  json.sponsor_image tour.sponsor_picture.url(:large)
end
if !tour.tour_locations.nil?
  tmp = tour.tour_locations.map(&:location_id)
  json.locations do
    json.array! tmp
  end
end

if tour.area
  json.area tour.area.id
end

if tour.tour_challenge
  #json.challenge tour.challenge.id
  json.challenge tour.tour_challenge, partial: 'api/v2/methods/blob/challenges', as: :link_challenge
end
if !tour.approved
  json.approved false
emd
if !tour.disabled
  json.disabled true
end