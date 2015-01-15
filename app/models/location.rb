class Location < ActiveRecord::Base
  belongs_to :tour
  has_one :rating
  has_one :challenge

  # TODO: put missing pngs in place
  has_attached_file :picture, :styles => { :medium => "400x300>" }, :default_url => "/images/:style/missing.png"
  validates_attachment_content_type :picture, :content_type => /\Aimage\/.*\Z/

  validates :name, presence: true
  validates :description, presence: true
  validates :address, presence: true
  validates :lat, presence: true
  validates :long, presence: true
end
