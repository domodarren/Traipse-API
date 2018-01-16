class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :trackable, :validatable,
         :omniauthable, :omniauth_providers => [:facebook, :google_oauth2]

  has_and_belongs_to_many :tours
  has_and_belongs_to_many :locations
  has_and_belongs_to_many :hints
  has_many :answers
  has_many :challenges, through: :answers
  has_many :user_areas
  has_many :areas, through: :user_areas
  has_many :area_admins
  has_many :administrated_areas, :through => :area_admins, :source => :area
  has_many :custom_traipses, dependent: :destroy
  has_many :tours, dependent: :nullify
  
  accepts_nested_attributes_for :area_admins, :reject_if => :all_blank, :allow_destroy => true
  accepts_nested_attributes_for :administrated_areas

  

  before_save :ensure_authentication_token

  #CREATE INDEX user_txt_idx ON users USING GIN (to_tsvector('english', (email || ' ' || name)));
  #SELECT * FROM users
  #WHERE to_tsvector('english', (email || ' ' || name)) @@ plainto_tsquery('english','carmel');

  def self.from_omniauth(auth)
    #first try and auth an existing user
    user = where(provider: auth.provider, uid: auth.uid).first
    if user.nil?
      #if not found then look for a matching email user
      user = where(email: auth.info.email).first
      if user.nil?
        #register a new user
        pass = Devise.friendly_token[0,20]
        user = self.create(name: auth.info.name, email: auth.info.email, password: pass, password_confirmation: pass, provider: auth.provider, uid: auth.uid)
        user.save!
      else
        #update email user with the new auth
        user.provider = auth.provider
        user.uid = auth.uid
        user.save!
      end
    end
    user
  end
  
  def self.from_email(name, email, provider, id)
    user = where(email: email).first
    if user.nil?
      #register a new user
      pass = Devise.friendly_token[0,20]
      user = self.create(name: name, email: email, password: pass, password_confirmation: pass, provider: provider, uid: id)
      user.save!
    else
      user.provider = provider
      user.uid = id
      user.save!
    end
    user
  end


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
    self.answers.joins(challenge: {location_challenges: :location}).where(correct: true).each do |answer|
      correct_solutions += (answer.challenge.difficulty || 0) * 2
    end

    bonuses_completed = 0
    self.answers.joins({challenge: {tour_challenges: :tour}}).where(correct: true).each do |bonus|
      tour_bonus = 25#Challenge.find(bonus.challenge_id).tour.locations.size * 5
      bonuses_completed += tour_bonus
    end

    hints_unlocked + correct_solutions + bonuses_completed
  end
  
  def leaderboard_positions
    positions = {"overall" => (User.where("total_points > ?",self.total_points).count + 1)}
    UserArea.where(user_id: self.id).each do |user_area|
      positions[user_area.area_id] = UserArea.where("points > ?", user_area.points).count + 1
    end
    positions
  end

  def points_by_area(area_id)
    area = Area.find(area_id)
    area_locations = area.location_ids
    area_tours = area.tour_ids

    # deduct 2 points for each hint used
    hints_penalty = 0
    self.hints.where(bonus: false).each do |hint|
      hint_challenge = Challenge.find(hint.challenge_id)

      if (area_locations & hint_challenge.locations.pluck(:id)).any?
        hints_penalty += -2
      end
    end

    # add points for each correct answer
    correct_solutions = 0
    self.answers.where(correct: true).joins(challenge: {location_challenges: :location}).each do |answer|
      solution_challenge = Challenge.find(answer.challenge_id)

      if (area_locations & solution_challenge.locations).any?
        correct_solutions += (answer.challenge.difficulty || 0) * 2
      end
    end

    # add tour bonus points for tour answer, bonus points is 5 per location
    bonus_completed = 0
    self.answers.where(correct: true).joins({challenge: {tour_challenges: :tour}}).each do |bonus|

      bonus_challenge = Challenge.find(bonus.challenge_id)
      bonus_tours = bonus_challenge.tours

      if (area_tours & bonus_tours.pluck(:id)).any?
        bonus_tour_points = 25#bonus_tour.locations.size * 5
        bonus_completed += bonus_tour_points
      end
    end

    points = hints_penalty + correct_solutions + bonus_completed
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
