class Area < ActiveRecord::Base
  has_many :tours
  has_many :locations

  ## searching
  searchkick
end
