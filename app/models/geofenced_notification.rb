class GeofencedNotification < ApplicationRecord
  belongs_to :area
  belongs_to :location
  
  validates_associated :area, :location
  
  # TODO: put missing pngs in place
  has_attached_file :image, :styles => { :medium => "400x300>", :large => "1024x768>", :thumb => "70x94>" }, :default_url => ":style/missing.png"
  validates_attachment_content_type :image, :content_type => /\Aimage\/.*\Z/

end
