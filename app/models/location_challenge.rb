class LocationChallenge < ApplicationRecord
  belongs_to :location
  belongs_to :challenge
  belongs_to :tour, optional: true
  accepts_nested_attributes_for :challenge
  
  after_save :updateAreaTimestamp
  
  private
    def updateAreaTimestamp
      areas = AreaLocation.where(location_id: self.location_id).pluck(:area_id).uniq
      if areas && areas.length > 0
        Area.where(:id => areas).update_all(last_edit: Time.now.getutc.to_i)
      end
    end

end
