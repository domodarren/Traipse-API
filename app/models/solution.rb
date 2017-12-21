class Solution < ApplicationRecord
  belongs_to :challenge
  before_save :delete_image, if: ->{ remove_image == '1' && !image_updated_at_changed? }
  
  has_attached_file :image, :styles => { :medium => "400x300>", :large => "1024x768>", :thumb => "70x94>" }, :default_url => ":style/missing.png"
  validates_attachment_content_type :image, :content_type => /\Aimage\/.*\Z/
  attr_accessor :remove_image
  
  private
    def delete_image
      self.image = nil
    end
end
