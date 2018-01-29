class TourLocation < ApplicationRecord
  belongs_to :location
  belongs_to :tour
  accepts_nested_attributes_for :location
  
  after_save :updateAreaTimestamp
  
  def self.reportObject(id, start_date, end_date)
    
    TourLocation.select("tour_locations.*, locations.name AS location_name, count(DISTINCT attempts.user_id) AS user_attempted, count(DISTINCT correct.user_id) AS user_correct")
      .joins('JOIN locations on locations.id=tour_locations.location_id')
      .joins('LEFT JOIN location_challenges on location_challenges.location_id=locations.id')
      .joins(sanitize_sql(['LEFT JOIN answers AS attempts ON attempts.challenge_id=location_challenges.challenge_id AND attempts.updated_at >= ? AND attempts.updated_at <= ?',start_date,end_date]))
      .joins(sanitize_sql(['LEFT JOIN answers AS correct ON correct.challenge_id=location_challenges.challenge_id AND correct.correct = true AND correct.updated_at >= ? AND correct.updated_at <= ?',start_date,end_date]))
      .where('tour_locations.tour_id=?', id)
      .group('tour_locations.id, locations.id')
      .order('tour_locations.order ASC')
  end
  
  private
    def updateAreaTimestamp
      areas = AreaLocation.where(location_id: self.location_id).pluck(:area_id).uniq
      if areas && areas.length > 0
        Area.where(:id => areas).update_all(last_edit: Time.now.getutc.to_i)
      end
    end

end
