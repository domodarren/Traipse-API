class Api::V2::MethodsController < ApplicationController
  skip_before_action :authenticate_user!, only: [:blob, :areas]
  before_action :handle_different_param_encodings, only: [:tours, :locations, :hints, :areas]

  def areas
    if params[:lat] && params[:lng]
      @near_areas = Area.select('areas.*, count(tours.active) as num_tours').joins('LEFT OUTER JOIN tours ON tours.area_id=areas.id AND tours.active=true').group('areas.id').near([params[:lat], params[:lng]], 75)
    end
    if(params[:id])
      @requested = Array(Area.select('areas.*, count(tours.active) as num_tours').joins('LEFT OUTER JOIN tours ON tours.area_id=areas.id AND tours.active=true').group('areas.id').find(params[:id]))
    elsif params[:ids]# && params[:ids].length > 0
      @requested = Array(Area.select('areas.*, count(tours.active) as num_tours').joins('LEFT OUTER JOIN tours ON tours.area_id=areas.id AND tours.active=true').group('areas.id').find(params[:ids].split(',')))
    else
      @all_areas = Array(Area.all.select('areas.*, count(tours.active) as num_tours').joins('LEFT OUTER JOIN tours ON tours.area_id=areas.id AND tours.active=true').group('areas.id').order('areas.id ASC'))
    end
  end

  def blob
    if params[:id]
      @area = Area.find(params[:id])
      if user_signed_in? && current_user.traipse_admin?
        #return unapproved stuff for admins
        @locations = Location.includes(:availabilities, :gallery_images, :area_locations, :tour_locations, location_challenges: {challenge: [:hints, :solutions]}).where(area_locations: {area_id: params[:id]}, disabled: false) #.order(position: :asc)
      else
        @locations = Location.includes(:availabilities, :gallery_images, :area_locations, :tour_locations, location_challenges: {challenge: [:hints, :solutions]}).where(area_locations: {area_id: params[:id]}, approved: true, disabled: false) #.order(position: :asc)
      end
      @tours = Tour.includes({tour_locations: :location}, :area, tour_challenge: {challenge: [:hints, :solutions]}).where(area_id: params[:id], 'challenges.disabled': false, 'locations.disabled': false)
      
      #chall = Challenge.joins(:location_challenges, :tour_challenges).includes()
      #@challenges = chall.where('location_challenges.location_id': @locations.map(&:id)).or(chall.where('tour_challenges.tour_id': @tours.map(&:id)))
      
    else
      custom_error(["No area id passed to request blob for - ensure that the request contains an id parameter"])
    end
  end
  
  def admin_areas
    if params[:lat] && params[:lng]
      @near_areas = Area.select('areas.*, count(tours.active) as num_tours').joins('LEFT OUTER JOIN tours ON tours.area_id=areas.id').group('areas.id').near([params[:lat], params[:lng]], 75)
    end
    if(params[:id])
      @requested = Array(Area.select('areas.*, count(tours.active) as num_tours').joins('LEFT OUTER JOIN tours ON tours.area_id=areas.id').group('areas.id').find(params[:id]))
    elsif params[:ids]# && params[:ids].length > 0
      @requested = Array(Area.select('areas.*, count(tours.active) as num_tours').joins('LEFT OUTER JOIN tours ON tours.area_id=areas.id').group('areas.id').find(params[:ids].split(',')))
    else
      @all_areas = Array(Area.all.select('areas.*, count(tours.active) as num_tours').joins('LEFT OUTER JOIN tours ON tours.area_id=areas.id').group('areas.id').order('areas.id ASC'))
    end
  end

  def admin_blob
    if params[:id]
      @area = Area.find(params[:id])
      if user_signed_in? && current_user.traipse_admin?
        #return unapproved stuff for admins
        @locations = Location.includes(:availabilities, :gallery_images, :area_locations, :tour_locations, location_challenges: {challenge: [:hints, :solutions]}).where(area_locations: {area_id: params[:id]}) #.order(position: :asc)
      else
        @locations = Location.includes(:availabilities, :gallery_images, :area_locations, :tour_locations, location_challenges: {challenge: [:hints, :solutions]}).where(area_locations: {area_id: params[:id]}) #.order(position: :asc)
      end
      @tours = Tour.includes({tour_locations: :location}, :area, tour_challenge: {challenge: [:hints, :solutions]}).where(area_id: params[:id])
      
      #chall = Challenge.joins(:location_challenges, :tour_challenges).includes()
      #@challenges = chall.where('location_challenges.location_id': @locations.map(&:id)).or(chall.where('tour_challenges.tour_id': @tours.map(&:id)))
      
    else
      custom_error(["No area id passed to request blob for - ensure that the request contains an id parameter"])
    end
  end

  def player_data
    @tours = current_user.tours
    @locations = current_user.locations
    @hints = current_user.hints
    @challenges = current_user.challenges_completed
    @points = current_user.points
    @user_areas = current_user.user_areas
  end

  # Methods below could but in their own controllers, but keeping them here since it's pretty simple for now.
  def add_tours
    params[:ids].each do |t_id|
      #check this relationship doesn't already exist
      if current_user.tour_ids.index(t_id) == nil
        current_user.tour_ids.push(t_id);
      end
    end
    if current_user.save
      ok
    else
      failed_transaction
    end
  end

  def add_locations
    params[:ids].each do |l_id|
      if current_user.location_ids.index(l_id) == nil
        current_user.location_ids.push(l_id);
      end
    end
    if current_user.save
      ok
    else
      failed_transaction
    end
  end

  def add_hints
    params[:ids].each do |h_id|
      if current_user.hint_ids.index(h_id) == nil
        current_user.hint_ids.push(h_id);
      end
    end
    if current_user.save
      ok
    else
      failed_transaction
    end
  end

  def answer
    if (params[:location_id] || params[:tour_id]) && params[:challenge_id]
      
      if params[:created_at]
        c_at = Time.at(params[:created_at] / 1000.0)
      end
      if params[:updated_at]
        u_at = Time.at(params[:updated_at] / 1000.0)
      end
      
      if params[:solution_id]
        solution = Solution.find(params[:solution_id])
      elsif !params[:body].blank?
        input = params[:body].downcase
        solution = Solution.all.where('challenge_id=? AND lower(text)=?', params[:challenge_id], input).first
      end
      
      challenge = Challenge.includes(:locations, :tours).find(params[:challenge_id])
      #TODO: change this to a createOrUpdate
      answer = Answer.where(user_id: current_user.id, challenge_id: params[:challenge_id]).first
      
      updated = false
      
      if answer.exists?
        #only update if a new answer and it wasn't already correct
        if !answer.correct && !solution.nil? 
            answer.body = solution.text
            answer.correct = solution.correct
            answer.solution_id = solution.id
            updated = true
        end
        
        # OR if created_at and updated_at passed use them to update answer fields for time at location tracking
        if c_at && (!answer.created_at || c_at < answer.created_at)
          answer.created_at = c_at
          updated = true
        end
        if u_at && (!answer.updated_at || u_at > answer.updated_at)
          answer.updated_at = u_at
          updated = true
        end
      else
        if !solution.nil?
          answer = current_user.answers.build(body: solution.text, challenge: challenge, solution_id: solution.id)
        else
          answer = current_user.answers.build(challenge: challenge)
        end
        updated = true
        #if created_at and updated_at passed use them to update answer fields for time at location tracking
        if c_at && (!answer.created_at || c_at < answer.created_at)
          answer.created_at = c_at
        end
        if u_at #creating it for first time with updated time
          answer.updated_at = u_at
        end
      end
      
      user = User.include(:hints).find(current_user.id).where('hints.bonus = false AND hints.challenge_id = ?', challenge.id)
      
      #TODO: update to handle multiple tours per challenge (shouldn't happen but is possible in data model)
      #      would need to know which area they were answerng for OR update the output format to allow for multiple area 
      if challenge.bonus && challenge.tours && challenge.tours.length > 0
        area_id = challenge.tours[0].area_id
      else
        area_id = challenge.locations[0].area_id
      end
      user_area = UserArea.find_by(user_id: user.id, area_id: area_id)
      
      if updated && !solution.nil?
        
        if solution && solution.correct
          answer.correct = true
          #new correct answer
          
          points = 0
          if challenge.bonus && challenge.tours && challenge.tours[0]
            points = 25 - (user.hints.count * 2)
          else
            points = (challenge.diffulty * 2) - (user.hints.count * 2)
          end
          user.total_points += points
          
          reward_points = 0
          if params[:location_id] && challenge.locations && challenge.locations.length > 0
            challenge.locations.each do |loc|
              if loc.id == params[:location_id]
                reward_points = loc.reward_points
              end
            end
          elsif params[:tour_id] && challenge.tours && challenge.tours.length > 0
            challenge.tours.each do |tou|
              if tou.id == params[:tour_id]
                reward_points = tou.reward_points
              end
            end
          end
  
          if answer.save
            if user.save
              if user_area
                user_area.points += points
                user_area.reward_points += reward_points
                if user_area.save
                  render json: {success: true, correct: true, points_gained: points, total_points: user.total_points, area_points: user_area.points, area_reward_points: user_area.reward_points}, status: :ok
                else
                  render json: {success: false, correct: true, message: 'Failed to save updated areascore, but did save correct answer and total score'}
                end
              else
                UserArea.create(user_id: user.id, area_id: area.id, points: points, reward_points: reward_points)
                render json: {success: true, correct: true, points_gained: points, total_points: user.total_points, area_points: points, area_reward_points: reward_points}, status: :ok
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
          reward_points = 0;
          
          if user_area
            area_points = user_area.points;
            area_reward_points = user_area.reward_points;
          end
          if answer.save
            render json: {success: true, correct: false, points_gained: 0, total_points: user.total_points, area_points: area_points, area_reward_points: area_reward_points}, status: :ok
          else
            render json: {success: false, correct: false, message: 'Failed to save answer data for wrong answer'}
          end
        end
      else
        #no change...
        area_points = 0;
        if user_area
          area_points = user_area.points;
          area_reward_points = user_area.reward_points;
        end
        render json: {success: true, correct: answer.correct, points_gained: 0, total_points: user.total_points, area_points: area_points, area_reward_points: area_reward_points, message: 'No change, we\'ve either seen that answer before or you\'d already answered this challenge correctly'}, status: :ok
      end
    elsif !(params[:location_id] || params[:tour_id])
      custom_error(["No location or tour id passed to answer - ensure that the request contains a location_id or tour_id parameter"])
    else
      custom_error(["No chellenge id passed to answer - ensure that the request contains a challenge_id parameter"])
    end
  end

  # assumed we're only rating locations
  def rate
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
