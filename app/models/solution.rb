class Solution < ApplicationRecord
  belongs_to :challenge
  
  has_attached_file :image, :styles => { :medium => "400x300>", :large => "1024x768>", :thumb => "70x94>" }, :default_url => ":style/missing.png"
  validates_attachment_content_type :image, :content_type => /\Aimage\/.*\Z/
  attr_accessor :remove_image
  
  def remove_image=(remove)
    self.image = nil if remove == '1'
  end
end
