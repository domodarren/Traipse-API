class Area < ActiveRecord::Base
  has_many :tours
  has_many :area_locations
  has_many :locations, through: :area_locations
  has_many :user_areas
  has_many :users, through: :user_areas

  def self.update_points
    Area.all.each do |area|
      User.all.each do |user|
        points = user.points_by_area(area.id)

        if points && points > 0
          user_area = UserArea.find_by(user_id: user.id, area_id: area.id)

          if user_area
            user_area.points = points
            user_area.save
          else
            UserArea.create(user_id: user.id, area_id: area.id, points: points)
          end

        end
      end
    end
  end

end
