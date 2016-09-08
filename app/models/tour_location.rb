class TourLocation < ActiveRecord::Base
  belongs_to :location
  belongs_to :tour
  accepts_nested_attributes_for :location
end
