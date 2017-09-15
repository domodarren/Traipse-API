class Api::V1::MethodsController < ApplicationController
  skip_before_action :authenticate_user!, only: [:blob]
  #before_action :handle_different_param_encodings, only: [:tours, :locations, :hints]

  def blob
    if params[:lat] && params[:lng]
      @locations = Location.near([params[:lat], params[:lng]], 75).where(approved: true, disabled: false).order(position: :asc).eager_load(:challenges, :tours, :users, :availabilities, :gallery_images, :areas)

      if @locations.any?
        @tours = Tour.joins(:tour_locations => :location).where(tour_locations: {location_id: @locations.map(&:id)}, locations: {disabled: false}).distinct.includes(:challenge, :tour_locations, :area)
      else
        @tours = []
      end
    else
      @locations = Location.includes(:challenges, :tours, :users, :availabilities, :gallery_images, :areas).where({approved: true, disabled: false, 'challenges.disabled': false}).order(position: :asc)
      @tours = Tour.joins(:tour_locations => :location).where({tour_locations: {location_id: @locations.map(&:id)}, locations: {disabled: false}, 'challenges.disabled': false}).distinct.includes(:challenge, :tour_locations, :area)
    end
    
    #
    #@tours.each do |tour|
    #  tour.locations.sort_by
    #end
  
    
    #@challenges = Challenge.all
    #@challenges = Challenge.eager_load(:hints)
    
    #chall = Challenge.joins(:location_challenges, :tour_challenges).references(:location_challenges, :tour_challenges).includes(:hints, :solutions)
    #@challenges = chall.where('location_challenges.location_id': @locations.map(&:id)).or(chall.where('tour_challenges.tour_id': @tours.map(&:id)))
    
    loc_chall = Challenge.left_joins(:location_challenges, :tour_challenges).references(:location_challenges, :tour_challenges).where('location_challenges.location_id': @locations.map(&:id))
    tour_chall = Challenge.left_joins(:location_challenges, :tour_challenges).references(:location_challenges, :tour_challenges).where('tour_challenges.tour_id': @tours.map(&:id)) 
    
    @challenges = loc_chall.or(tour_chall).includes(:location_challenges, :hints, :solutions)
    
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
    current_user.tour_ids =  params.permit([:ids]).to_h.values[:ids]
    if current_user.save
      ok
    else
      failed_transaction
    end
  end

  def locations
    current_user.location_ids =  params.permit([:ids]).to_h.values[:ids]
    if current_user.save
      ok
    else
      failed_transaction
    end
  end

  def hints
    logger.debug "Params:           #{params.inspect}" 
    logger.debug "Params permitted: #{params.permit([:ids]).inspect}" 
    logger.debug "Params to hash:   #{params.permit([:ids]).to_h.inspect}" 

    logger.debug "Current user: #{current_user.inspect}" 
    logger.debug "hints: #{current_user.hint_ids.inspect}"
    logger.debug "hint hash passed: #{params.permit([:ids]).to_h}"
    logger.debug "hint values passed: #{params.permit([:ids]).to_h.values}"
    current_user.hint_ids =  params.permit([:ids]).to_h.values[:ids]
    logger.debug "Set user hints to: #{current_user.hint_ids.inspect}"
    logger.debug "Current user: #{current_user.inspect}" 
    if current_user.save
      ok
    else
      failed_transaction
    end
  end

  def answers
    input = nil
    hparams = params.permit([:body, :challenge_id]).to_h
    
    if !hparams[:body].blank?
      input = hparams[:body].downcase
    end
    challenge = Challenge.includes(:location, :tour).find(hparams[:challenge_id])
    #TODO: change this to a createOrUpdate
    answer = Answer.where(user_id: current_user.id, challenge_id: hparams[:challenge_id]).first
    
    updated = false
    
    if answer.exists?
      #only update if a new answer and it wasn't already correct
      if !(input.nil? || answer.correct || answer.body == input)
          answer.body = input
          updated = true
      end
    else
      answer = current_user.answers.build(body: input, challenge: challenge)
      updated = true
    end
    
    if challenge.bonus && challenge.tour
      area_id = challenge.tour.area_id
    else
      area_id = challenge.location.area_id
    end
    user = User.include(:hints).find(current_user.id).where('hints.bonus = false AND hints.challenge_id = ?', challenge.id).first
    user_area = UserArea.find_by(user_id: user.id, area_id: area_id)
    
    if updated && !input.nil?
      solution = Solution.all.where('challenge_id=? AND lower(text)=?', hparams[:challenge_id], answer.body).first
      
      if solution && solution.correct
        answer.correct = true
        #new correct answer
        
        points = 0
        if challenge.bonus && challenge.tour
          points = 25 - (user.hints.count * 2)
        else
          points = (challenge.diffulty * 2) - (user.hints.count * 2)
        end
        user.total_points += points

        if answer.save
          if user.save
            if user_area
              user_area.points += points
              if user_area.save
                render json: {success: true, correct: true, points_gained: points, total_points: user.total_points, area_points: user_area.points}, status: :ok
              else
                render json: {success: false, correct: true, message: 'Failed to save updated areascore, but did save correct answer and total score'}
              end
            else
              UserArea.create(user_id: user.id, area_id: area.id, points: points)
              render json: {success: true, correct: true, points_gained: points, total_points: user.total_points, area_points: points}, status: :ok
            end
          else
            render json: {success: false, correct: true, message: 'Failed to save updated score, but did save correct answer'}
          end
        else
          render json: {success: false, correct: true, message: 'Failed to save answer data for correct answer'}
        end
        
      else 
        #new wrong answer or no answer (just opening challenge)
        answer.correct = false
        area_points = 0;
        if user_area
          area_points = user_area.points;
        end
        if answer.save
          render json: {success: true, correct: false, points_gained: 0, total_points: user.total_points, area_points: area_points}, status: :ok
        else
          render json: {success: false, correct: false, message: 'Failed to save answer data for wrong answer'}
        end
      end
    else
      #no change...
      area_points = 0;
      if user_area
        area_points = user_area.points;
      end
      render json: {success: true, correct: answer.correct, points_gained: 0, total_points: user.total_points, area_points: area_points, message: 'No change, we\'ve either seen that answer before or you\'d already answered this challenge correctly'}, status: :ok
    end
  end

  # assumed we're only rating locations
  def ratings
    hparams = params.permit([:location_id, :stars]).to_h
    location = Location.find(hparams[:location_id])
    location.ratings.build(user: current_user, stars: hparams[:stars])
    if location.save
      ok
    else
      failed_transaction
    end
  end

  private

  #def handle_different_param_encodings
  #  if params[:ids].is_a?(Hash)
  #    params[:ids] = params[:ids].values
  #  end
  #end
end
