class Location < ApplicationRecord
  after_save :updateAreaTimestamp

  has_many :ratings, as: :rateable
  has_many :tour_locations
  has_many :tours, through: :tour_locations
  
  has_many :area_locations
  has_many :areas, through: :area_locations
  
  has_many :availabilities, dependent: :destroy
  
  has_many :location_challenges, dependent: :destroy
  has_many :challenges, through: :location_challenges, dependent: :destroy
  
  has_many :gallery_images, dependent: :destroy
  accepts_nested_attributes_for :location_challenges, allow_destroy: true
  accepts_nested_attributes_for :challenges, allow_destroy: true
  accepts_nested_attributes_for :availabilities, allow_destroy: true
  accepts_nested_attributes_for :tour_locations
  accepts_nested_attributes_for :tours
  accepts_nested_attributes_for :gallery_images
  has_and_belongs_to_many :users

  acts_as_list scope: :tour

  # TODO: put missing pngs in place
  has_attached_file :picture, :styles => { :medium => "400x300>", :large => "1024x768>", :thumb => "70x94>" }, :default_url => ":style/missing.png"
  validates_attachment_content_type :picture, :content_type => /\Aimage\/.*\Z/

  # Completed picture file attachment
  has_attached_file :completed_picture, :styles => { :medium => "400x300>", :large => "1024x768>", :thumb => "70x94>" }, :default_url => ":style/missing.png"
  validates_attachment_content_type :completed_picture, :content_type => /\Aimage\/.*\Z/

  has_attached_file :audio
  validates_attachment_content_type :audio, :content_type => ['audio/mpeg', 'audio/x-mpeg', 'audio/mp3', 'audio/x-mp3', 'audio/mpeg3', 'audio/x-mpeg3', 'audio/mpg', 'audio/x-mpg', 'audio/x-mpegaudio']


  reverse_geocoded_by :lat, :lng

  validates :name, presence: true
  validates :description, presence: true
  validates :address, presence: true
  validates :lat, presence: true
  validates :lng, presence: true

  #CREATE INDEX location_txt_idx ON locations USING GIN (to_tsvector('english', (address || ' ' || name || ' ' || description || ' ' || notes)));
  #SELECT * FROM locations
  #WHERE to_tsvector('english', (address || ' ' || name || ' ' || description || ' ' || notes)) @@ plainto_tsquery('english','church sampson');


  private
  
    def updateAreaTimestamp
      areas = AreaLocation.where(location_id: self.id).pluck(:area_id).uniq
      if areas && areas.length > 0
        Area.where(:id => areas).update_all(last_edit: Time.now.getutc.to_i)
      end
    end

end
