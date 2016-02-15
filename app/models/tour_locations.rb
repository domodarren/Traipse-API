class TourLocations < ActiveRecord::Base
  belongs_to :location
  belongs_to :tour
end
