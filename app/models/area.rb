class Area < ApplicationRecord
  has_many :tours
  has_many :area_locations
  has_many :locations, through: :area_locations
  has_many :user_areas
  has_many :users, through: :user_areas
  has_many :area_admins
  has_many :admins, :through => :area_admins, :source => :user
  has_many :geofenced_notifications
  has_many :push_notifications
  has_many :challenges, dependent: :destroy
    
  accepts_nested_attributes_for :area_admins, :reject_if => :all_blank, :allow_destroy => true
  accepts_nested_attributes_for :area_locations, :reject_if => :all_blank, allow_destroy: true
  accepts_nested_attributes_for :challenges, :reject_if => :all_blank, :allow_destroy => true
  accepts_nested_attributes_for :tours
  accepts_nested_attributes_for :admins
  accepts_nested_attributes_for :geofenced_notifications, :reject_if => :all_blank, allow_destroy: true
  accepts_nested_attributes_for :push_notifications, :reject_if => :all_blank, allow_destroy: true
  
  has_attached_file :intro_image, :styles => { :medium => "400x300>", :large => "1024x768>", :thumb => "70x94>" }, :default_url => ":style/missing.png"
  validates_attachment_content_type :intro_image, :content_type => /\Aimage\/.*\Z/
  attr_accessor :remove_intro_image
  def remove_intro_image=(remove)
    self.intro_image = nil if remove == '1'
  end
  
  reverse_geocoded_by :lat, :lng
  
  validates :name, presence: true
  validates :lat, presence: true
  validates :lng, presence: true
  
  before_save :updateAreaTimestampAndReassociateLocations

  attr_accessor :skip_callbacks

  def self.update_points
    Area.all.each do |area|
      User.all.each do |user|
        points = user.points_by_area(area.id)

        if points && points > 0
          user_area = UserArea.find_by(user_id: user.id, area_id: area.id)

          if user_area
            user_area.points = points
            user_area.save
          else
            UserArea.create(user_id: user.id, area_id: area.id, points: points)
          end

        end
      end
    end
  end
  
  def self.reportObject(id, start_date, end_date)
    #break this up - retrieve list of all relevant answers, location ansers and tour answers (concat loc and tour for all)
    #then use the arrays of ids in the tour query
    
    loc_challenges = Challenge.joins('JOIN location_challenges on location_challenges.challenge_id=challenges.id')
      .joins('JOIN area_locations ON area_locations.location_id=location_challenges.location_id')
      .where('area_locations.area_id = ?', id).pluck(:id)    
    loc_answers = Answer.where(challenge_id: loc_challenges).where('answers.updated_at >= ? AND answers.updated_at <= ?',start_date, end_date)
    users_attempted_locs = loc_answers.count()
    loc_correct_answers = loc_answers.where('correct = true')
    correct_locs = loc_correct_answers.count()
    
    tour_challenges = Challenge.joins('JOIN tour_challenges on tour_challenges.challenge_id=challenges.id')
      .joins('JOIN tours on tours.id=tour_challenges.tour_id')
      .where('tours.area_id = ?', id).pluck(:id)
    tour_answers = Answer.where(challenge_id: tour_challenges).where('answers.updated_at >= ? AND answers.updated_at <= ?',start_date, end_date)
    attempted_tour_challenge = tour_answers.count()
    tour_correct_answers = tour_answers.where('correct = true')
    tour_challenge_correct = tour_correct_answers.count()
    
    all_answers = Answer.where(id: (loc_answers.pluck(:id) + tour_answers.pluck(:id)))
    users_active = all_answers.distinct.count('user_id')
    
    Area.select("areas.*, " + users_active.to_s + " AS users_active, " + users_attempted_locs.to_s + " AS users_attempted_locs, " +  correct_locs.to_s + " AS correct_locs, " + attempted_tour_challenge.to_s + " AS attempted_tour_challenge, " + tour_challenge_correct.to_s + " AS tour_challenge_correct")
      .find(id)
  end
  
  private
    def updateAreaTimestampAndReassociateLocations
      self.last_edit = Time.now.getutc.to_i

      if self.skip_callbacks == nil || :lat_changed? || :lng_changed? || :radius_miles_changed?
        valid = []
        self.skip_callbacks = true
        #add all relevant locations to the area
        Location.suppress do
          Area.suppress do
            @near_locations = Location.near([self.lat, self.lng], self.radius_miles)
            @near_locations.each do |nl|
              if self.radius_miles >= nl.distance
                valid.push(nl.id);
                if !nl.areas.exists?(self.id)
                  nl.skip_callbacks = true
                  nl.areas << self
                  nl.save
                  nl.skip_callbacks = false
                end
              end
            end
            
            #remove irrelevant locations
            #reduced_area_ids = self.area_ids.delete_if { |x| !valid.include? x }
            #if (self.area_ids-reduced_area_ids).any?
            #  self.area_ids(reduced_area_ids)
            #end
            
            area_locations = AreaLocation.where(area_id: self.id)
            area_locations.each do |al|
              if !valid.include? al.location_id
                al.destroy
              end
            end
          end
        end
        self.skip_callbacks = nil
      end
    end
end
