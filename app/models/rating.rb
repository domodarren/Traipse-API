class Rating < ApplicationRecord
  belongs_to :rateable, required: false, polymorphic: true
  belongs_to :user, required: false

  validates :rateable_id, presence: true
  validates :user, presence: true
  validates :stars, presence: true, inclusion: 1..5
end
