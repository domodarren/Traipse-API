class TourLocation < ApplicationRecord
  belongs_to :location
  belongs_to :tour
  accepts_nested_attributes_for :location
  
  after_save :updateAreaTimestamp
  
  private
    def updateAreaTimestamp
      areas = AreaLocation.where(location_id: self.location_id).pluck(:area_id).distinct
      if areas && areas.length > 0
        Area.where(:id => areas).update_all(last_edit: Time.now.getutc.to_i)
      end
    end

end
