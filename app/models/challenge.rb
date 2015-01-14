class Challenge < ActiveRecord::Base
  belongs_to :challengeable, polymorphic: true
  has_one :hint

  validates :question, presence: true
  validates :solutions, presence: true
  validates :challengeable_id, presence: true
end
