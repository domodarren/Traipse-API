class Hint < ActiveRecord::Base
  belongs_to :challenge

  validates :challenge, presence: true

  def bonus?
    self.challenge.location.blank?
  end
end
