class Tour < ActiveRecord::Base
  include Elasticsearch::Model
  include Elasticsearch::Model::Callbacks

  has_many :ratings, as: :rateable
  has_and_belongs_to_many :users
  has_many :tour_locations
  has_many :locations, through: :tour_locations
  belongs_to :area
  has_one :challenge, dependent: :destroy
  accepts_nested_attributes_for :locations
  accepts_nested_attributes_for :challenge

  after_create :assign_tour_start

  # TODO: put missing pngs in place
  has_attached_file :picture, :styles => { :medium => "400x300>" }, :default_url => "img/:style/missing.png"
  validates_attachment_content_type :picture, :content_type => /\Aimage\/.*\Z/

  validates :name, presence: true

  private

    # give the tour a start if not assigned
    def assign_tour_start
      if self.start.nil?
        if self.locations.any?
          self.start = self.locations.first.id
          self.save
        end
      end
    end

    # This is what elasticsearch uses to index the model.
    # If you want anything to be searchable, put it here.
    def as_indexed_json(options = {})
      as_json(only: [:name])
    end
end
