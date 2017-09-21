class Tour < ApplicationRecord
  has_many :ratings, as: :rateable
  has_and_belongs_to_many :users
  has_many :tour_locations, -> { order(order: :asc) }
  has_many :locations, -> { order('tour_locations.order ASC') }, through: :tour_locations
  belongs_to :area
  
  has_one :tour_challenge, dependent: :destroy
  has_one :challenge, through: :tour_challenge, dependent: :destroy
  
  accepts_nested_attributes_for :tour_locations, :reject_if => :all_blank, :allow_destroy => true
  accepts_nested_attributes_for :locations
  accepts_nested_attributes_for :tour_challenge, :reject_if => :all_blank, :allow_destroy => true
  accepts_nested_attributes_for :challenge
  

  after_create :assign_tour_start
  after_save :updateAreaTimestamp

  has_attached_file :picture, :styles => { :medium => "400x300>", :large => "1024x768>", :thumb => "70x94>" }, :default_url => "assets/images/missing/:style/missing.png"
  validates_attachment_content_type :picture, :content_type => /\Aimage\/.*\Z/

  has_attached_file :sponsor_splash_picture, :styles => { :large => "1024x1024>", :thumb => "128x128>" }, :default_url => ""
  validates_attachment_content_type :sponsor_splash_picture, :content_type => /\Aimage\/.*\Z/

  has_attached_file :sponsor_picture, :styles => { :large => "512x128>", :thumb => "128x32>" }, :default_url => ""
  validates_attachment_content_type :sponsor_picture, :content_type => /\Aimage\/.*\Z/

  validates :name, presence: true

  #CREATE INDEX tour_txt_idx ON tours USING GIN (to_tsvector('english', (name || ' ' || description || ' ' || sponsor_text)));
  #SELECT * FROM tours
  #WHERE to_tsvector('english', (name || ' ' || description || ' ' || sponsor_text)) @@ plainto_tsquery('english','families downtown');

  private

    # give the tour a start if not assigned
    def assign_tour_start
      if self.start.nil?
        if self.locations.any?
          self.start = self.locations.first.id
          self.save
        end
      end
    end
    
    def updateAreaTimestamp
      Area.where(:id => self.area_id).update_all(last_edit: Time.now.getutc.to_i)
    end

end
