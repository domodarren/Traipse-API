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
  
  reverse_geocoded_by :lat, :lng
  
  validates :name, presence: true
  validates :lat, presence: true
  validates :lng, presence: true
  
  before_save :updateAreaTimestamp
      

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
  
  private
    def updateAreaTimestamp
      self.last_edit = Time.now.getutc.to_i
    end

end
