class Tour < ActiveRecord::Base
  has_many :user_tours
  has_many :users, through: :user_tours
  has_many :location_tours
  has_many :locations, through: :location_tours
  has_many :challenges

  # TODO: put missing pngs in place
  has_attached_file :picture, :styles => { :medium => "400x300>" }, :default_url => "/images/:style/missing.png"
  validates_attachment_content_type :picture, :content_type => /\Aimage\/.*\Z/
end
