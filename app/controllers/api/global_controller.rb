class Api::GlobalController < ApplicationController
  def blob
    @tours = Tour.all
    @locations = Location.all
    @challenges = Challenge.all
    @hints = Hint.all
  end
end