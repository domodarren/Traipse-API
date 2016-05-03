namespace :points do
  task update_areas: :environment do 
    Area.update_points

    User.all.each do |user|
      user.total_points = user.points
      user.save
    end
  end
end