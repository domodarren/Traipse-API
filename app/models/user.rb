class User < ActiveRecord::Base
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :trackable, :validatable

  has_and_belongs_to_many :tours
  has_and_belongs_to_many :locations
  has_and_belongs_to_many :hints
  has_many :answers

  has_many :challenges, through: :answers

  before_save :ensure_authentication_token


  # TODO: use caching for this
  def challenges_completed
    Challenge.joins(:answers).where(answers: { user_id: self.id, correct: true }).distinct
  end

  def challenges_attempted
    Challenge.joins(:answers).where(answers: { user_id: self.id, correct: false }).distinct

  end

  # TODO: replace with sql
  def points
    hints_unlocked = self.hints.where(bonus: false).size * -2
    correct_solutions = 0
    self.answers.where(correct: true).joins({challenge: :location}).each do |answer|
      correct_solutions += (answer.challenge.location.difficulty || 0) * 2
    end
    bonuses_completed = self.answers.where(correct: true).joins({challenge: :tour}).size * 25
    hints_unlocked + correct_solutions + bonuses_completed
  end


  private

  def ensure_authentication_token
    if authentication_token.blank?
      self.authentication_token = generate_authentication_token
    end
  end

  def generate_authentication_token
    loop do
      token = Devise.friendly_token
      break token unless User.where(authentication_token: token).first
    end
  end
end
