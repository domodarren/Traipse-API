class AreaLocation < ApplicationRecord

  belongs_to :area 
  belongs_to :location
  after_save :updateAreaTimestamp
  
  validates_associated :area, :location
  
  private
    def updateAreaTimestamp
      Area.where(:id => self.area_id).update_all(last_edit: Time.now.getutc.to_i)
    end

end
