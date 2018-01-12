class CustomTraipseLocation < ApplicationRecord
  belongs_to :custom_traipse, dependent: :destroy
  belongs_to :location, dependent: :destroy
  
  validates_associated :custom_traipse
  validates_associated :location
end
