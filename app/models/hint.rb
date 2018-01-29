class Hint < ApplicationRecord
  belongs_to :challenge
  has_and_belongs_to_many :users
  
  has_attached_file :image, :styles => { :medium => "400x300>", :large => "1024x768>", :thumb => "70x94>" }, :default_url => ":style/missing.png"
  validates_attachment_content_type :image, :content_type => /\Aimage\/.*\Z/
  attr_accessor :remove_image
  def remove_image=(remove)
    self.image = nil if remove == '1'
  end
  
  has_attached_file :audio
  validates_attachment_content_type :audio, :content_type => ['audio/mpeg', 'audio/x-mpeg', 'audio/mp3', 'audio/x-mp3', 'audio/mpeg3', 'audio/x-mpeg3', 'audio/mpg', 'audio/x-mpg', 'audio/x-mpegaudio']
  attr_accessor :remove_audio
  def remove_audio=(remove)
    self.audio = nil if remove == '1'
  end
  
  validates :body, presence: true

end
