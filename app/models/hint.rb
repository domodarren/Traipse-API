class Hint < ActiveRecord::Base
  belongs_to :challenge
  has_and_belongs_to_many :users

  has_attached_file :image, :styles => { :medium => "400x300>", :large => "1024x768>", :thumb => "70x94>" }, :default_url => "img/:style/missing.png"
  validates_attachment_content_type :image, :content_type => /\Aimage\/.*\Z/
  
  validates :body, presence: true
end
