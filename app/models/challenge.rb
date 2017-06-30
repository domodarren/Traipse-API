class Challenge < ActiveRecord::Base
  #include Elasticsearch::Model
  #include Elasticsearch::Model::Callbacks

  belongs_to :tour
  belongs_to :location
  has_many :hints, dependent: :destroy
  has_many :answers
  accepts_nested_attributes_for :hints, allow_destroy: true

  scope :bonus, -> { where(location_id: nil) }

  #CREATE INDEX challenge_txt_idx ON challenges USING GIN (to_tsvector('english', (question || ' ' || success_text)));
  #SELECT * FROM challenges WHERE to_tsvector('english', (question || ' ' || success_text)) @@ plainto_tsquery('city baltimore');


  #def build_solution
  #  ""
  #end
  #
  #def build_solutions
  #  {}
  #end

  def solutions_text=(val)
    self.solutions = val.strip.split(',')
  end
  
  def solutions_text
    if self.solutions.empty?
      "{}"
    else
      self.solutions.join(',')
    end
  end

  #private
  #
  #  # This is what elasticsearch uses to index the model.
  #  # If you want anything to be searchable, put it here.
  #  def as_indexed_json(options = {})
  #    as_json(only: [:question, :solutions])
  #  end
end
