class GalleryImage < ApplicationRecord
  belongs_to :location
  
  has_attached_file :image, :styles => { :medium => "400x300>", :large => "1024x768>", :thumb => "94x70>" }, :default_url => "assets/images/missing/:style/missing.png"
  validates_attachment_content_type :image, :content_type => /\Aimage\/.*\Z/
  
end
