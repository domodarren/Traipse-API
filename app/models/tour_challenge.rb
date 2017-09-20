class TourChallenge < ApplicationRecord
  belongs_to :tour
  belongs_to :challenge
  accepts_nested_attributes_for :challenge
  accepts_nested_attributes_for :tour
  
  after_save :updateAreaTimestamp
  
  private
    def updateAreaTimestamp
      areas = Tour.where(id: self.tour_id).pluck(:area_id).uniq
      if areas && areas.length > 0
        Area.where(:id => areas).update_all(last_edit: Time.now.getutc.to_i)
      end
    end

end
