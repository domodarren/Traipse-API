class ChallengeCategory < ApplicationRecord
  belongs_to :challenge
  belongs_to :category
  
  validates_associated :challenge
  validates_associated :category
  
  validates_uniqueness_of :category_id, :scope => :challenge_id
end
