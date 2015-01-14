class Rating < ActiveRecord::Base
  belongs_to :rateable, polymorphic: true
  belongs_to :user

  validates :rateable_id, presence: true
  validates :user, presence: true
  validates :stars, presence: true, inclusion: 1..5
end
