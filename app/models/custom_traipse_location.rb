class CustomTraipseLocation < ApplicationRecord
  belongs_to :custom_traipse
  belongs_to :location
  
  validates_associated :custom_traipse
  validates_associated :location
end
