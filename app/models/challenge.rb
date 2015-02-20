class Challenge < ActiveRecord::Base
  belongs_to :tour
  belongs_to :location
  has_many :hints

  validates :solutions, presence: true
  validates :tour, presence: true

  scope :bonus, -> { where(location_id: nil) }
end
