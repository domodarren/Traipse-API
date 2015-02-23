class Api::GlobalController < ApplicationController

  skip_before_filter :authenticate_user!, only: [:blob]

  def blob
    @tours = Tour.all
    @locations = Location.all
    @challenges = Challenge.all
    @hints = Hint.all
  end
end