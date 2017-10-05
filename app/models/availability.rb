class Availability < ApplicationRecord
  belongs_to :location

  validates_presence_of :start_time, :end_time, :week_day
  enum week_day: [:sunday, :monday, :tuesday, :wednesday, :thursday, :friday, :saturday]
  
end
