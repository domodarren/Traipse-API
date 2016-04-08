class Challenge < ActiveRecord::Base
  include Elasticsearch::Model
  include Elasticsearch::Model::Callbacks

  belongs_to :tour
  belongs_to :location
  has_many :hints, dependent: :destroy
  has_many :answers
  accepts_nested_attributes_for :hints, allow_destroy: true

  ## searching
  searchkick word_start: [:question, :solutions]

  # validates :solutions, presence: true

  scope :bonus, -> { where(location_id: nil) }

  def solutions_text=(val)
    self.solutions = val.strip.split(',')
  end

  def solutions_text
    self.solutions.join(',')
  end
end
