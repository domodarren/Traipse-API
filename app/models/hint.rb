class Hint < ActiveRecord::Base
  belongs_to :challenge
  has_and_belongs_to_many :users

  validates :challenge, presence: true

  def bonus?
    self.challenge && self.challenge.location.blank?
  end
end
