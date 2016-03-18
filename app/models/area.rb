class Area < ActiveRecord::Base
  has_many :tours
  has_many :locations
  has_many :users, through: :user_area

  ## searching
  searchkick

  def update_points
    Area.all.each do |area|
      

    end
  end

end
