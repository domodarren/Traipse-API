class AreaLocation < ActiveRecord::Base

  belongs_to :area 
  belongs_to :location 

end
