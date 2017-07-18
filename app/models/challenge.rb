class Challenge < ActiveRecord::Base
  #include Elasticsearch::Model
  #include Elasticsearch::Model::Callbacks

  enum challenge_type: {
    text:                   'text',
    numeric:                'numeric',
    numeric_dials:          'numeric_dials',
    numeric_bikelock:       'numeric_bikelock',
    multiple_choice:        'multiple_choice',
    image_reveal:           'image_reveal',
    order_horizontal:       'order_horizontal',
    order_vertical:         'order_vertical'
  }

  belongs_to :tour
  belongs_to :location
  has_many :hints, -> { order('hints.order ASC') }, dependent: :destroy
  has_many :answers
  has_many :solutions, -> { order('solutions.order ASC') }, dependent: :destroy
  accepts_nested_attributes_for :hints, allow_destroy: true
  accepts_nested_attributes_for :solutions, allow_destroy: true

  scope :bonus, -> { where(location_id: nil) }
  
  has_attached_file :image, :styles => { :medium => "400x300>", :large => "1024x768>", :thumb => "70x94>" }, :default_url => "img/:style/missing.png"
  validates_attachment_content_type :image, :content_type => /\Aimage\/.*\Z/

  #CREATE INDEX challenge_txt_idx ON challenges USING GIN (to_tsvector('english', (question || ' ' || success_text)));
  #SELECT * FROM challenges WHERE to_tsvector('english', (question || ' ' || success_text)) @@ plainto_tsquery('city baltimore');



  #def solutions_text=(val)
  #  self.solutions = val.strip.split(',')
  #end
  #
  def solutions_text
    self.solutions.pluck(:text)
  end

  #private
  #
  #  # This is what elasticsearch uses to index the model.
  #  # If you want anything to be searchable, put it here.
  #  def as_indexed_json(options = {})
  #    as_json(only: [:question, :solutions])
  #  end
end
