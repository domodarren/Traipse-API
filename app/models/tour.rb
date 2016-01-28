class Tour < ActiveRecord::Base
  has_many :ratings, as: :rateable
  has_and_belongs_to_many :users
  has_many :locations
  has_many :challenges, dependent: :destroy
  accepts_nested_attributes_for :locations
  accepts_nested_attributes_for :challenges

  # TODO: put missing pngs in place
  has_attached_file :picture, :styles => { :medium => "400x300>" }, :default_url => "/img/:style/missing.png"
  validates_attachment_content_type :picture, :content_type => /\Aimage\/.*\Z/
end
