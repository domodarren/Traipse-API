class AreaLocation < ApplicationRecord

  belongs_to :area 
  belongs_to :location
  after_save :updateAreaTimestamp
  
  validates_associated :area, :location
  
  def self.reportObject(id, start_date, end_date)
    
    AreaLocation.select("area_locations.*, locations.name AS location_name, count(DISTINCT attempts.user_id) AS user_attempted, count(DISTINCT correct.user_id) AS user_correct")
      .joins('JOIN locations on locations.id=area_locations.location_id')
      .joins('LEFT JOIN location_challenges on location_challenges.location_id=locations.id')
      .joins(sanitize_sql(['LEFT JOIN answers AS attempts ON attempts.challenge_id=location_challenges.challenge_id AND attempts.updated_at >= ? AND attempts.updated_at <= ?',start_date,end_date]))
      .joins(sanitize_sql(['LEFT JOIN answers AS correct ON correct.challenge_id=location_challenges.challenge_id AND correct.correct = true AND correct.updated_at >= ? AND correct.updated_at <= ?',start_date,end_date]))
      .where('area_locations.area_id=?', id)
      .group('area_locations.id, locations.id')
      .order('locations.name ASC')
  end
  
  private
    def updateAreaTimestamp
      Area.where(:id => self.area_id).update_all(last_edit: Time.now.getutc.to_i)
    end

end
