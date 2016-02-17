class Availability < ActiveRecord::Base
  belongs_to :location

  validates_presence_of :start_time, :end_time, :date
  enum date: [:sunday, :monday, :tuesday, :wednesday, :thursday, :friday, :saturday]
end
