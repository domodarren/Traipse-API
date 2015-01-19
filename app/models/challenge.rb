class Challenge < ActiveRecord::Base
  belongs_to :challengeable, polymorphic: true
  has_many :hint

  validates :solutions, presence: true
  validates :challengeable_id, presence: true
end
