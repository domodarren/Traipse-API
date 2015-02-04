class Location < ActiveRecord::Base
  has_one :rating
  has_one :challenge
  has_many :location_tours
  has_many :tours, through: :location_tours

  # TODO: put missing pngs in place
  has_attached_file :picture, :styles => { :medium => "400x300>" }, :default_url => "/images/:style/missing.png"
  validates_attachment_content_type :picture, :content_type => /\Aimage\/.*\Z/

  validates :name, presence: true
  validates :description, presence: true
  validates :address, presence: true
  validates :lat, presence: true
  validates :long, presence: true
end
