class CustomTraipse < ApplicationRecord
  belongs_to :area
  belongs_to :user, dependent: :destroy
  belongs_to :challenge, dependent: :destroy
  has_many :custom_traipse_locations, dependent: :destroy
  has_many :locations, through: :custom_traipse_locations
  
  validates_associated :area
  validates_associated :user
  
end
