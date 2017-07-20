class Answer < ActiveRecord::Base
  belongs_to :user
  belongs_to :challenge
  belongs_to :solution

  validates :user, presence: true
  validates :challenge, presence: true
end
