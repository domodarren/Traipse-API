class Challenge < ApplicationRecord
  #include Elasticsearch::Model
  #include Elasticsearch::Model::Callbacks

  enum challenge_type: {
    text:                   'text',
    numeric:                'numeric',
    numeric_dials:          'numeric_dials',
    numeric_bikelock:       'numeric_bikelock',
    multiple_choice:        'multiple_choice',
    image_reveal:           'image_reveal',
    order_horizontal:       'order_horizontal',
    order_vertical:         'order_vertical'
  }

  before_save :delete_image, if: ->{ remove_image == '1' && !image_updated_at_changed? }
  before_save :delete_audio, if: ->{ remove_audio == '1' && !audio_updated_at_changed? }

  #belongs_to :tour, optional: true
  #belongs_to :location, optional: true
  
  belongs_to :area, optional: true
  
  has_many :location_challenges
  has_many :locations, through: :location_challenges
  
  has_many :challenge_categories, dependent: :destroy
  has_many :categories, through: :challenge_categories
  
  has_many :tour_challenges
  has_many :tours, through: :tour_challenges
  
  has_many :hints, -> { order('hints.order ASC') }, dependent: :destroy
  has_many :answers
  has_many :solutions, -> { order('solutions.order ASC') }, dependent: :destroy
  
  accepts_nested_attributes_for :hints, allow_destroy: true
  accepts_nested_attributes_for :solutions, allow_destroy: true
  accepts_nested_attributes_for :challenge_categories, allow_destroy: true

  after_save :updateAreaTimestamp

  scope :bonus, -> { where(location_id: nil) }
  
  has_attached_file :image, :styles => { :medium => "400x300>", :large => "1024x768>", :thumb => "70x94>" }, :default_url => ":style/missing.png"
  validates_attachment_content_type :image, :content_type => /\Aimage\/.*\Z/
  attr_accessor :remove_image

  has_attached_file :audio
  validates_attachment_content_type :audio, :content_type => ['audio/mpeg', 'audio/x-mpeg', 'audio/mp3', 'audio/x-mp3', 'audio/mpeg3', 'audio/x-mpeg3', 'audio/mpg', 'audio/x-mpg', 'audio/x-mpegaudio']
  attr_accessor :remove_audio

  #CREATE INDEX challenge_txt_idx ON challenges USING GIN (to_tsvector('english', (question || ' ' || success_text)));
  #SELECT * FROM challenges WHERE to_tsvector('english', (question || ' ' || success_text)) @@ plainto_tsquery('city baltimore');

  def solutions_text
    self.solutions.map(&:text)
  end

  private
  
    def delete_image
      self.image = nil
    end
  
    def delete_audio
      self.audio = nil
    end
  
    def updateAreaTimestamp
      if !(self.tours.nil? || self.tours.empty?)
        areas = self.tours.pluck(:area_id).uniq
      elsif !(self.locations.nil? || self.locations.empty?)
        areas = AreaLocation.where(location_id: self.locations.pluck(:id)).distinct.pluck(:area_id)
      end
      
      Area.where(:id => areas).update_all(last_edit: Time.now.getutc.to_i)
      
    end
      
end
