class Tour < ApplicationRecord
  has_many :ratings, as: :rateable
  has_and_belongs_to_many :users
  has_many :tour_locations, -> { order(order: :asc) }
  has_many :locations, -> { order('tour_locations.order ASC') }, through: :tour_locations
  belongs_to :area
  has_many :tours, dependent: :nullify
  
  has_one :tour_challenge, dependent: :destroy
  has_one :challenge, through: :tour_challenge, dependent: :destroy
  
  accepts_nested_attributes_for :tour_locations, :reject_if => :all_blank, :allow_destroy => true
  accepts_nested_attributes_for :locations
  accepts_nested_attributes_for :tour_challenge, :reject_if => :all_blank, :allow_destroy => true
  accepts_nested_attributes_for :challenge
  
  after_save :updateAreaTimestamp
  
  before_save :delete_picture, if: ->{ remove_picture == '1' && !picture_updated_at_changed? }
  before_save :delete_sponsor_splash_picture, if: ->{ remove_sponsor_splash_picture == '1' && !sponsor_splash_picture_updated_at_changed? }
  before_save :delete_sponsor_picture, if: ->{ remove_sponsor_picture == '1' && !sponsor_picture_updated_at_changed? }
  
  has_attached_file :picture, :styles => { :medium => "400x300>", :large => "1024x768>", :thumb => "70x94>" }, :default_url => ":style/missing.png"
  validates_attachment_content_type :picture, :content_type => /\Aimage\/.*\Z/
  attr_accessor :remove_picture

  has_attached_file :sponsor_splash_picture, :styles => { :large => "1024x1024>", :thumb => "128x128>" }, :default_url => ""
  validates_attachment_content_type :sponsor_splash_picture, :content_type => /\Aimage\/.*\Z/
  attr_accessor :remove_sponsor_splash_picture
  
  has_attached_file :sponsor_picture, :styles => { :large => "512x128>", :thumb => "128x32>" }, :default_url => ""
  validates_attachment_content_type :sponsor_picture, :content_type => /\Aimage\/.*\Z/
  attr_accessor :remove_sponsor_picture
  
  validates :name, presence: true

  #CREATE INDEX tour_txt_idx ON tours USING GIN (to_tsvector('english', (name || ' ' || description || ' ' || sponsor_text)));
  #SELECT * FROM tours
  #WHERE to_tsvector('english', (name || ' ' || description || ' ' || sponsor_text)) @@ plainto_tsquery('english','families downtown');
  
  def self.reportObject(id, start_date, end_date)
    #break this up - retrieve list of all relevant answers, location ansers and tour answers (concat loc and tour for all)
    #then use the arrays of ids in the tour query
    
    loc_challenges = Challenge.joins('JOIN location_challenges on location_challenges.challenge_id=challenges.id')
      .joins('JOIN tour_locations ON tour_locations.location_id=location_challenges.location_id')
      .where('tour_locations.tour_id = ?', id).pluck(:id)    
    loc_answers = Answer.where(challenge_id: loc_challenges).where('answers.updated_at >= ? AND answers.updated_at <= ?',start_date, end_date)
    users_attempted_locs = loc_answers.distinct.count('user_id')
    loc_correct_answers = loc_answers.where('correct = true')
    correct_locs = loc_correct_answers.count()
    
    tour_challenges = Challenge.joins('JOIN tour_challenges on tour_challenges.challenge_id=challenges.id')
      .where('tour_challenges.tour_id = ?', id).pluck(:id)
    tour_answers = Answer.where(challenge_id: tour_challenges).where('answers.updated_at >= ? AND answers.updated_at <= ?',start_date, end_date)
    attempted_tour_challenge = tour_answers.distinct.count('user_id')
    tour_correct_answers = tour_answers.where('correct = true')
    tour_challenge_correct = tour_correct_answers.count()
    
    all_answers = Answer.where(id: (loc_answers.pluck(:id) + tour_answers.pluck(:id)))
    users_active = all_answers.distinct.count('user_id')
    
    Tour.select("tours.*, " + users_active.to_s + " AS users_active, " + users_attempted_locs.to_s + " AS users_attempted_locs, " +  correct_locs.to_s + " AS correct_locs, " + attempted_tour_challenge.to_s + " AS attempted_tour_challenge, " + tour_challenge_correct.to_s + " AS tour_challenge_correct")
      .find(id)
  end
  
  def self.areaReportObject(id, start_date, end_date)
    
    Tour.select("tours.*, count(DISTINCT attempts.user_id) AS user_attempted, count(DISTINCT correct.user_id) AS user_correct")
      .joins('LEFT JOIN tour_challenges on tour_challenges.tour_id=tours.id')
      .joins(sanitize_sql(['LEFT JOIN answers AS attempts ON attempts.challenge_id=tour_challenges.challenge_id AND attempts.updated_at >= ? AND attempts.updated_at <= ?',start_date,end_date]))
      .joins(sanitize_sql(['LEFT JOIN answers AS correct ON correct.challenge_id=tour_challenges.challenge_id AND correct.correct = true AND correct.updated_at >= ? AND correct.updated_at <= ?',start_date,end_date]))
      .where('tours.area_id=?', id)
      .group('tours.id')
      .order('tours.name ASC')
  end
  
  private
    def delete_picture
      self.picture = nil
    end
  
    def delete_sponsor_splash_picture
      self.sponsor_splash_picture = nil
    end
  
    def delete_sponsor_picture
      self.sponsor_picture = nil
    end

    def updateAreaTimestamp
      Area.where(:id => self.area_id).update_all(last_edit: Time.now.getutc.to_i)
    end

end
