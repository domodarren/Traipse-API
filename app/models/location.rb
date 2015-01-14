class Location < ActiveRecord::Base
  belongs_to :tour
  has_one :rating
  has_one :challenge

  validates :name, presence: true
  validates :description, presence: true
  validates :address, presence: true
  validates :lat, presence: true
  validates :long, presence: true
end
