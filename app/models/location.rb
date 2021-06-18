class Location < ApplicationRecord
  has_many :ratings, as: :rateable
  has_many :tour_locations
  has_many :tours, through: :tour_locations
  has_many :area_locations, dependent: :destroy
  has_many :areas, through: :area_locations
  has_many :availabilities, dependent: :destroy
  has_many :location_challenges, dependent: :destroy
  has_many :challenges, through: :location_challenges, dependent: :destroy
  has_many :geofenced_notifications
  has_many :gallery_images, dependent: :destroy
  has_and_belongs_to_many :users, dependent: :nullify
  
  accepts_nested_attributes_for :location_challenges, allow_destroy: true
  accepts_nested_attributes_for :challenges, allow_destroy: true
  accepts_nested_attributes_for :availabilities, allow_destroy: true
  accepts_nested_attributes_for :tour_locations, allow_destroy: true
  accepts_nested_attributes_for :area_locations, allow_destroy: true
  accepts_nested_attributes_for :tours
  accepts_nested_attributes_for :gallery_images, allow_destroy: true

  after_save :updateAreaAssociationsAndTimestamp

  acts_as_list scope: :tour

  attr_accessor :skip_callbacks

  # TODO: put missing pngs in place
  has_attached_file :picture, :styles => { :medium => "400x300>", :large => "1024x768>", :thumb => "70x94>" }, :default_url => ":style/missing.png"
  validates_attachment_content_type :picture, :content_type => /\Aimage\/.*\Z/
  attr_accessor :remove_picture
  def remove_picture=(remove)
    self.picture = nil if remove == '1'
  end
  
  # Completed picture file attachment
  has_attached_file :completed_picture, :styles => { :medium => "400x300>", :large => "1024x768>", :thumb => "70x94>" }, :default_url => ":style/missing.png"
  validates_attachment_content_type :completed_picture, :content_type => /\Aimage\/.*\Z/
  attr_accessor :remove_completed_picture
  def remove_completed_picture=(remove)
    self.completed_picture = nil if remove == '1'
  end
  
  has_attached_file :audio
  validates_attachment_content_type :audio, :content_type => ['audio/mpeg', 'audio/x-mpeg', 'audio/mp3', 'audio/x-mp3', 'audio/mpeg3', 'audio/x-mpeg3', 'audio/mpg', 'audio/x-mpg', 'audio/x-mpegaudio']
  attr_accessor :remove_audio
  def remove_audio=(remove)
    self.audio = nil if remove == '1'
  end

  reverse_geocoded_by :lat, :lng

  validates :name, presence: true
  validates :description, presence: true
  validates :address, presence: true
  validates :lat, presence: true
  validates :lng, presence: true

  #CREATE INDEX location_txt_idx ON locations USING GIN (to_tsvector('english', (address || ' ' || name || ' ' || description || ' ' || notes)));
  #SELECT * FROM locations
  #WHERE to_tsvector('english', (address || ' ' || name || ' ' || description || ' ' || notes)) @@ plainto_tsquery('english','church sampson');

  def self.reportObject(id, start_date, end_date)
    #break this up - retrieve list of all relevant answers, location ansers and tour answers (concat loc and tour for all)
    #then use the arrays of ids in the tour query
    
    loc_challenges = Challenge.joins('JOIN location_challenges on location_challenges.challenge_id=challenges.id')
      .where('location_challenges.location_id = ?', id).pluck(:id)    
    loc_answers = Answer.where(challenge_id: loc_challenges).where('answers.updated_at >= ? AND answers.updated_at <= ?',start_date, end_date)
    users_attempted_locs = loc_answers.distinct.count('user_id')
    loc_correct_answers = loc_answers.where('correct = true')
    correct_locs = loc_correct_answers.distinct.count('user_id')
    
    Location.select("locations.*, " + users_attempted_locs.to_s + " AS users_attempted_locs, " +  correct_locs.to_s + " AS correct_locs")
      .find(id)
  end
  
  private
    def updateAreaAssociationsAndTimestamp
      if :skip_callbacks == nil
        valid = []
        Area.suppress do
          #add location to all relevant areas
          @near_areas = Area.near([self.lat, self.lng], 100)
          @near_areas.each do |a|
            if a.radius_miles >= a.distance
              valid.push(a.id);
              if !a.locations.exists?(self.id)
                a.skip_callbacks = true
                a.locations << self
                a.save
                a.skip_callbacks = false
              end
            end
          end
          
          #remove location from irrelevant areas
          #reduced_area_ids = self.area_ids.delete_if { |x| !valid.include? x }
          #if (self.area_ids-reduced_area_ids).any?
          #  self.area_ids(reduced_area_ids)
          #end
          
          area_locations = AreaLocation.where(location_id: self.id)
          area_locations.each do |al|
            if !valid.include? al.area_id
              al.destroy
            end
          end
          
          if areas && areas.length > 0
            Area.where(:id => areas).update_all(last_edit: Time.now.getutc.to_i)
          end
        end
      end
    end
end
