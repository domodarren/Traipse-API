class Api::V1::MethodsController < ApplicationController
  skip_before_filter :authenticate_user!, only: [:blob]
  before_filter :handle_different_param_encodings, only: [:tours, :locations, :hints]

  def blob
    if params[:lat] && params[:lng]
      @locations = Location.near([params[:lat], params[:lng]], 75).where(approved: true, disabled: false).order(position: :asc).eager_load(:challenges, :tours, :users, :availabilities, :gallery_images)

      if @locations.any?
        @tours = Tour.joins(:tour_locations).where(tour_locations: {location_id: @locations.map(&:id)}).uniq.eager_load(:challenge)
      else
        @tours = []
      end
    else
      @locations = Location.includes(:challenges, :tours, :users, :availabilities, :gallery_images).where({approved: true, disabled: false, 'challenges.disabled': false}).order(position: :asc)
      @tours = Tour.includes(:challenge).joins(:tour_locations => :location).where({tour_locations: {location_id: @locations.map(&:id)}, locations: {disabled: false}, 'challenges.disabled': false}).uniq
    end
    
    #
    #@tours.each do |tour|
    #  tour.locations.sort_by
    #end
  
    
    #@challenges = Challenge.all
    #@challenges = Challenge.eager_load(:hints)
    
    query = Challenge.unscoped.where(location_id: @locations.map(&:id), tour_id: @tours.map(&:id))
    @challenges = Challenge.includes(:hints,:solutions).where(query.where_values.inject(:or))
    @hints = Hint.where(challenge_id: @challenges.map(&:id))
    #@hints = Hint.all
    
    @areas = Area.all
  end

  def player_data
    @tours = current_user.tours
    @locations = current_user.locations
    @hints = current_user.hints
    @challenges = current_user.challenges_completed
    @points = current_user.points
  end

  # Methods below could but in their own controllers, but keeping them here since it's pretty simple for now.

  def tours
    current_user.tour_ids = params[:ids]
    if current_user.save
      ok
    else
      failed_transaction
    end
  end

  def locations
    current_user.location_ids = params[:ids]
    if current_user.save
      ok
    else
      failed_transaction
    end
  end

  def hints
    current_user.hint_ids = params[:ids]
    if current_user.save
      ok
    else
      failed_transaction
    end
  end

  def answers
    #challenge = Challenge.find(params[:challenge_id])
    #answer = current_user.answers.build(body: params[:body], challenge: challenge)
    #answer.correct = challenge.solutions.map(&:downcase).include?(answer.body.downcase)

    challenge = Challenge.find(params[:challenge_id])
    #TODO: change this to a createOrUpdate
    answer = current_user.answers.build(body: params[:body].downcase, challenge: challenge)
    solution = Solution.all.where('challenge_id=? AND lower(text)=?',params[:challenge_id], answer.body).first
    if solution && solution.correct
      answer.correct = true
    else
      answer.correct = false
    end
    
    #TODO: figure out and update score here
    
    if answer.save
      ok
    else
      failed_transaction
    end
  end

  # assumed we're only rating locations
  def ratings
    location = Location.find(params[:location_id])
    location.ratings.build(user: current_user, stars: params[:stars])
    if location.save
      ok
    else
      failed_transaction
    end
  end

  private

  def handle_different_param_encodings
    if params[:ids].is_a?(Hash)
      params[:ids] = params[:ids].values
    end
  end
end
