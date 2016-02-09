class Area < ActiveRecord::Base
  has_many :tours
  has_many :locations
end
