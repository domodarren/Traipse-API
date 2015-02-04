class Tour < ActiveRecord::Base
  has_many :user_tours
  has_many :users, through: :user_tours
  has_many :location_tours
  has_many :locations, through: :location_tours
end
