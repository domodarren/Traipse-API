class SocialShare < ApplicationRecord
  belongs_to :area, required: true
  belongs_to :user, required: true
  belongs_to :location, required: false
  belongs_to :tour, required: false
end
