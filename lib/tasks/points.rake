namespace :points do
  desc "Recalculate all user points (but not reward points)"
  task :update_leaderboards => :environment do 
    Area.update_points

    User.all.each do |user|
      user.total_points = user.points
      if user.total_points < 0
        user.total_points = 0
      end
      user.save
    end
  end
end