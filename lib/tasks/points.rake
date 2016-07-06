namespace :points do
  task update_leaderboards: :environment do 
    Area.update_points

    User.all.each do |user|
      user.total_points = user.points
      user.save
    end
  end
end