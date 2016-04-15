class Area < ActiveRecord::Base
  has_many :tours
  has_many :locations
  has_many :users, through: :user_area

  def update_points
    Area.all.each do |area|


    end
  end

end
