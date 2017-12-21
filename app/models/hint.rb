class Hint < ApplicationRecord
  belongs_to :challenge
  has_and_belongs_to_many :users
  before_save :delete_image, if: ->{ remove_image == '1' && !image_updated_at_changed? }
  before_save :delete_audio, if: ->{ remove_audio == '1' && !audio_updated_at_changed? }
  
  has_attached_file :image, :styles => { :medium => "400x300>", :large => "1024x768>", :thumb => "70x94>" }, :default_url => ":style/missing.png"
  validates_attachment_content_type :image, :content_type => /\Aimage\/.*\Z/
  attr_accessor :remove_image
  
  has_attached_file :audio
  validates_attachment_content_type :audio, :content_type => ['audio/mpeg', 'audio/x-mpeg', 'audio/mp3', 'audio/x-mp3', 'audio/mpeg3', 'audio/x-mpeg3', 'audio/mpg', 'audio/x-mpg', 'audio/x-mpegaudio']
  attr_accessor :remove_audio
  
  validates :body, presence: true

  private
    def delete_image
      self.image = nil
    end
    
    def delete_audio
      self.audio = nil
    end
end
