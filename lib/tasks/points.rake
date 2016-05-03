namespace :points do
  task update_areas: :environment do 
    Area.update_points
  end
end