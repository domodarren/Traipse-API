class Api::V2::MethodsController < ApplicationController
  skip_before_action :authenticate_user!, only: [:blob, :areas]
  before_action :handle_different_param_encodings, only: [:tours, :locations, :hints, :areas]

  # what radius in miles is considered "near" for getting the list of areas
  NEAR_DISTANCE = 5
  # radius to use in "big" distance query - which is just used for forcing the sort order to distance
  FAR_DISTANCE = 1500

  def areas
    if params[:lat] && params[:lng]
      @near_areas = Area.select('areas.*, count(DISTINCT tours.id) AS num_tours, count(DISTINCT tmp.challenges_id) AS num_custom_challenges, min(tmp.hint_count) AS min_custom_traipse_locations')
      .joins('JOIN tours ON tours.area_id=areas.id AND tours.approved=true AND tours.disabled=false')
      .joins('LEFT OUTER JOIN (SELECT area_id, challenges.id AS challenges_id, count(DISTINCT hints.id) AS hint_count FROM challenges JOIN hints ON hints.challenge_id = challenges.id GROUP BY challenges.id) AS tmp ON tmp.area_id=areas.id')
      .group('areas.id')
      .near([params[:lat], params[:lng]], NEAR_DISTANCE)
    end
    if(params[:id])
      @requested = Array(Area.select('areas.*, count(DISTINCT tours.id) AS num_tours, count(DISTINCT tmp.challenges_id) AS num_custom_challenges, min(tmp.hint_count) AS min_custom_traipse_locations')
                         .joins('JOIN tours ON tours.area_id=areas.id AND tours.approved=true AND tours.disabled=false')
                         .joins('LEFT OUTER JOIN (SELECT area_id, challenges.id AS challenges_id, count(DISTINCT hints.id) AS hint_count FROM challenges JOIN hints ON hints.challenge_id = challenges.id GROUP BY challenges.id) AS tmp ON tmp.area_id=areas.id')
                         .group('areas.id')
                         .find(params[:id]))
    elsif params[:ids]# && params[:ids].length > 0
      @requested = Array(Area.select('areas.*, count(DISTINCT tours.id) AS num_tours, count(DISTINCT tmp.challenges_id) AS num_custom_challenges, min(tmp.hint_count) AS min_custom_traipse_locations')
                         .joins('JOIN tours ON tours.area_id=areas.id AND tours.approved=true AND tours.disabled=false')
                         .joins('LEFT OUTER JOIN (SELECT area_id, challenges.id AS challenges_id, count(DISTINCT hints.id) AS hint_count FROM challenges JOIN hints ON hints.challenge_id = challenges.id GROUP BY challenges.id) AS tmp ON tmp.area_id=areas.id')
                         .group('areas.id')
                         .find(params[:ids].split(',')))
    else
      if params[:lat] && params[:lng]
        @all_areas = Array(Area.all.select('areas.*, count(DISTINCT tours.id) AS num_tours, count(DISTINCT tmp.challenges_id) AS num_custom_challenges, min(tmp.hint_count) AS min_custom_traipse_locations')
                         .joins('JOIN tours ON tours.area_id=areas.id AND tours.approved=true AND tours.disabled=false')
                         .joins('LEFT OUTER JOIN (SELECT area_id, challenges.id AS challenges_id, count(DISTINCT hints.id) AS hint_count FROM challenges JOIN hints ON hints.challenge_id = challenges.id GROUP BY challenges.id) AS tmp ON tmp.area_id=areas.id')
                         .group('areas.id')
                         .near([params[:lat], params[:lng]], FAR_DISTANCE)) #forces sort by distance from requested point
      else
        @all_areas = Array(Area.all.select('areas.*, count(DISTINCT tours.id) AS num_tours, count(DISTINCT tmp.challenges_id) AS num_custom_challenges, min(tmp.hint_count) AS min_custom_traipse_locations')
                         .joins('JOIN tours ON tours.area_id=areas.id AND tours.approved=true AND tours.disabled=false')
                         .joins('LEFT OUTER JOIN (SELECT area_id, challenges.id AS challenges_id, count(DISTINCT hints.id) AS hint_count FROM challenges JOIN hints ON hints.challenge_id = challenges.id GROUP BY challenges.id) AS tmp ON tmp.area_id=areas.id')
                         .group('areas.id')
                         .order('areas.name ASC')) #alpha sort as a default
	  end
    end
  end

  def blob
    if params[:id]
      @area = Area.find(params[:id])
      @locations = Location.includes(:availabilities, :gallery_images, :area_locations, :tour_locations, location_challenges: {challenge: [:hints, :solutions, :categories]}).where(area_locations: {area_id: params[:id], approved: true}, disabled: false).order('hints.order ASC', 'solutions.order ASC') #.order(position: :asc)
      @tours = Tour.includes({tour_locations: {location: :area_locations}}, :area, {tour_challenge: {challenge: [:hints, :solutions, :categories]}}).where(tours: {area_id: params[:id], disabled: false, approved: true}, area_locations: {area_id: params[:id], approved: true}, locations: {disabled: false}).order('tours.name ASC', 'tour_locations.order ASC', 'hints.order ASC', 'solutions.order ASC')
      @geofenced_notifications = GeofencedNotification.includes(:location).where(area_id: params[:id], disabled: false)
      @categories = Category.all.order('name ASC')
    else
      custom_error(["No area id passed to request blob for - ensure that the request contains an id parameter"])
    end
  end
  
  def filter_areas(array)
    out = []
    array.each do |a|
      if a.num_active_tours > 0 || current_user.traipse_admin || current_user.administrated_area_ids.include?(a.id) 
        out.push(a)
      end
    end
    out
  end
  
  #primarily releases the requirment that tours must exist in the area and be approved for it to show up
  def admin_areas
    if params[:lat] && params[:lng]
		area_scope = Area.select('areas.*, count(DISTINCT tours.id) AS num_tours, count(DISTINCT active_tours.id) AS num_active_tours, count(DISTINCT user_tours.id) AS num_user_tours, count(DISTINCT user_locations.id) AS num_user_locations, count(DISTINCT tmp.challenges_id) AS num_custom_challenges, min(tmp.hint_count) AS min_custom_traipse_locations')
		.joins('LEFT OUTER JOIN tours ON tours.area_id=areas.id')
		.joins('LEFT OUTER JOIN tours AS user_tours ON user_tours.area_id=areas.id AND user_tours.user_id=' + current_user.id.to_s)
		.joins('LEFT OUTER JOIN tours AS active_tours ON active_tours.area_id=areas.id AND active_tours.approved=true AND active_tours.disabled=false')
		.joins('LEFT OUTER JOIN area_locations ON area_locations.area_id=areas.id')
		.joins('LEFT OUTER JOIN locations AS user_locations ON area_locations.location_id=user_locations.id AND user_locations.user_id=' + current_user.id.to_s)
		.joins('LEFT OUTER JOIN (SELECT area_id, challenges.id AS challenges_id, count(DISTINCT hints.id) AS hint_count FROM challenges JOIN hints ON hints.challenge_id = challenges.id GROUP BY challenges.id) AS tmp ON tmp.area_id=areas.id')
		.group('areas.id')
        .near([params[:lat], params[:lng]], FAR_DISTANCE) #forces sort by distance from requested point
	else 
		area_scope = Area.select('areas.*, count(DISTINCT tours.id) AS num_tours, count(DISTINCT active_tours.id) AS num_active_tours, count(DISTINCT user_tours.id) AS num_user_tours, count(DISTINCT user_locations.id) AS num_user_locations, count(DISTINCT tmp.challenges_id) AS num_custom_challenges, min(tmp.hint_count) AS min_custom_traipse_locations')
		.joins('LEFT OUTER JOIN tours ON tours.area_id=areas.id')
		.joins('LEFT OUTER JOIN tours AS user_tours ON user_tours.area_id=areas.id AND user_tours.user_id=' + current_user.id.to_s)
		.joins('LEFT OUTER JOIN tours AS active_tours ON active_tours.area_id=areas.id AND active_tours.approved=true AND active_tours.disabled=false')
		.joins('LEFT OUTER JOIN area_locations ON area_locations.area_id=areas.id')
		.joins('LEFT OUTER JOIN locations AS user_locations ON area_locations.location_id=user_locations.id AND user_locations.user_id=' + current_user.id.to_s)
		.joins('LEFT OUTER JOIN (SELECT area_id, challenges.id AS challenges_id, count(DISTINCT hints.id) AS hint_count FROM challenges JOIN hints ON hints.challenge_id = challenges.id GROUP BY challenges.id) AS tmp ON tmp.area_id=areas.id')
		.group('areas.id')
        .order('areas.name ASC')
	end
      
    if params[:lat] && params[:lng]
      @near_areas = filter_areas(Array(area_scope.near([params[:lat], params[:lng]], NEAR_DISTANCE)))
    end
    if(params[:id])
      @requested = filter_areas(Array(area_scope.find(params[:id])))
    elsif params[:ids]# && params[:ids].length > 0
      @requested = filter_areas(Array(area_scope.find(params[:ids].split(','))))
    else
      @all_areas = filter_areas(Array(area_scope.order('areas.id ASC')))
    end
    render :areas
  end

  def admin_blob
    if params[:id]
      @area = Area.find(params[:id])
      if user_signed_in? && (current_user.traipse_admin? || (!current_user.administrated_area_ids.blank? && current_user.administrated_area_ids.include?(params[:id])))
        #return unapproved stuff for admins
        @locations = Location.includes(:availabilities, :gallery_images, :area_locations, :tour_locations, location_challenges: {challenge: [:hints, :solutions, :categories]}).where(area_locations: {area_id: params[:id]}) #.order(position: :asc)
        @tours = Tour.includes({tour_locations: :location}, :area, tour_challenge: {challenge: [:hints, :solutions, :categories]}).where(area_id: params[:id])
        @geofenced_notifications = GeofencedNotification.where(area_id: params[:id])
        @categories = Category.all.order('name ASC') 
      else 
        loc_scope = Location.includes(:availabilities, :gallery_images, :area_locations, :tour_locations, location_challenges: {challenge: [:hints, :solutions, :categories]})
        @locations = loc_scope.where(area_locations: {area_id: params[:id], approved: true}, disabled: false).or(loc_scope.where(area_locations: {area_id: params[:id]}, user_id: current_user.id)).order('hints.order ASC', 'solutions.order ASC') #.order(position: :asc)
      
        tour_scope = Tour.includes({tour_locations: :location}, :area, tour_challenge: {challenge: [:hints, :solutions, :categories]}).where(area_id: params[:id])
        filtered_locations = tour_scope.where('locations.disabled': false).or(tour_scope.where('locations.user_id': current_user.id))
        @tours = filtered_locations.where('tours.disabled': false, 'tours.approved': true).or(filtered_locations.where('tours.user_id': current_user.id)).order('tour_locations.order ASC', 'hints.order ASC', 'solutions.order ASC')
        @geofenced_notifications = GeofencedNotification.includes(:location).where(area_id: params[:id], disabled: false)
        @categories = Category.all.order('name ASC')
      end
      render :blob
    else
      custom_error(["No area id passed to request blob for - ensure that the request contains an id parameter"])
    end
  end

  def player_data
    @user = current_user
    @tours = current_user.tours
    @locations = current_user.locations
    @hints = current_user.hints
    @challenges = current_user.challenges_completed
    @points = current_user.total_points
    @user_areas = current_user.user_areas
    @custom_traipses = current_user.custom_traipses
    @leaderboard_positions = current_user.leaderboard_positions
    @area_admins = current_user.area_admins.pluck(:area_id)
  end

  def register_device
    params.permit!
    if params[:token].blank?
      custom_error(["No token passed to save"])
    else
      current_user.device_token = params[:token]
      if current_user.save
        ok
      else
        failed_transaction
      end
    end
  end

  # Methods below could but in their own controllers, but keeping them here since it's pretty simple for now.
  def add_tours
    params.permit!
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
    params.permit!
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
    params.permit!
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
    params.permit!
    if (params[:location_id] || params[:tour_id] || params[:custom_traipse_id]) && params[:challenge_id]
      
      if params[:created_at]
        c_at = Time.at(Integer(params[:created_at]) / 1000.0)
      end
      if params[:updated_at]
        u_at = Time.at(Integer(params[:updated_at]) / 1000.0)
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
      
      if answer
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
      
      user = current_user
      hints = Hint.where(id: user.hint_ids, challenge_id: challenge.id)
      
      if challenge.area_id
        area_id = challenge.area_id
      elsif challenge.tours && challenge.tours.length > 0
        area_id = challenge.tours[0].area_id
      else
        #TODO: need to handle multiple areas per locaiton
        area_id = challenge.locations[0].area_ids[0]
      end
      user_area = UserArea.find_by(user_id: user.id, area_id: area_id)
      
      if updated && !solution.nil?
        
        if solution && solution.correct
          answer.correct = true
          #new correct answer
          
          points = 0
          if params[:custom_traipse_id] || challenge.tours && challenge.tours[0]
            points = 25 - (hints.size * 2)
          else
            points = (challenge.difficulty * 2) - (hints.size * 2)
          end
          if points < 0
            points = 0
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
    params.permit!
    location = Location.find(params[:location_id])
    rating = Rating.create(user: current_user, stars: params[:stars])
    rating.update_attribute(:rateable, location)
    if rating.save
      ok
    else
      failed_transaction
    end
  end
  
  def social
    params.permit!
    if (params[:share_type] == 'facebook' || params[:share_type] == 'twitter')
      
      
      if (params[:location_id] && params[:area_id])
        social_share = SocialShare.find_or_create_by(area_id: params[:area_id].to_i, location_id: params[:location_id].to_i, user_id: current_user.id, tour_id: nil, custom_traipse_id: nil, share_type: params[:share_type])
      elsif (params[:tour_id])
        @tour = Tour.find(params[:tour_id].to_i)
        if @tour
          social_share = SocialShare.find_or_create_by(area_id: @tour.area_id, location_id: nil, user_id: current_user.id, tour_id: params[:tour_id].to_i, custom_traipse_id: nil, share_type: params[:share_type])
        else
          failed_transaction
        end
      elsif (params[:custom_traipse_id])
        @custom_traipse = CustomTraipse.find(params[:custom_traipse_id].to_i)
        if @custom_traipse
          social_share = SocialShare.find_or_create_by(area_id: @custom_traipse.area_id, location_id: nil, user_id: current_user.id, tour_id: nil, custom_traipse_id: params[:tour_id].to_i, share_type: params[:share_type])
        else
          failed_transaction
        end
      elsif (params[:area_id])
        social_share = SocialShare.find_or_create_by(area_id: params[:area_id].to_i, location_id: nil, user_id: current_user.id, tour_id: nil, custom_traipse_id: nil, share_type: params[:share_type])
      else
        custom_error(["Insufficient arguments. Shares must contain an area_id, location_id, tour_id or custom_traipse_id"])
        return
      end
      
      user_area = UserArea.find_or_create_by(user_id: current_user.id, area_id: params[:area_id].to_i)
        
      #if social_share && social_share.reward_points > 0
        #points already granted for this
      earned = 0;
      if social_share && (social_share.reward_points.nil? || social_share.reward_points == 0)
        #reward points not granted yet
        user_area.reward_points = user_area.reward_points + 5
        user_area.save
        earned += 5
        social_share.reward_points = 5
      end 
    
      if social_share.save
        render json: {success: true, area_id: social_share.area_id, reward_points_earned: earned, reward_points: user_area.reward_points, reward_points_spent: user_area.reward_points_spent, message: params[:share_type] + " share recorded. Reward points earned: " + earned.to_s + ", new balance: " + user_area.reward_points.to_s}
      else
        failed_transaction
      end
    else
      custom_error(["Unknown share type passed: " + (params[:share_type].nil? ? "nil" : params[:share_type].to_s)])
    end
  end
  
  def notification
    params.permit!
    if params[:id]
      @instance = PushNotificationInstance.find_by_id(params[:id])
      if @instance
        if @instance.user_id == current_user.id
          @notification = PushNotification.find(@instance.push_notification_id)
          @instance.read = true
          @instance.save
          
        else
          custom_error(["Notification instance id " + params[:id].to_s + " does not belong to your user"])
        end
      else
        custom_error(["Notification instance id " + params[:id].to_s + " not found!"])
      end
    else
      custom_error(["No notification instance id passed to retrieve - ensure that the request contains an id parameter"])
    end
  end
  
  def custom_traipse
    params.permit!
    
    if params[:custom_traipse_id]
      #get custom traipse
      
      @custom_traipse = CustomTraipse.includes(:challenge, :locations).find(params[:custom_traipse_id])
      
      if(!@custom_traipse.nil?)
        if @custom_traipse.user_id == current_user.id || @custom_traipse.shared?
          @the_challenge = @custom_traipse.challenge
          @locations = @custom_traipse.locations
        else
          custom_error(["Sorry, you dont have permission to access custom traipse " + params[:custom_traipse_id] + "!"])
        end
      else
        custom_error(["Custom traipse " + params[:custom_traipse_id] + " not found!"])
      end
    else
      #create custom traipse
              #filters to apply for challenge selection
        # area
        # num stops
        # not done it yet
        # categories
        # !difficulty
        
      if params[:area_id]
        if !Area.find(params[:area_id]).nil?
          if params[:location_ids]
            num_locations = params[:location_ids].size
            @locations = Location.joins(:area_locations).where("locations.id IN (?) AND area_locations.area_id = ?", params[:location_ids], params[:area_id])
            num_locations_found = @locations.size
            if num_locations_found == num_locations
              base_scope = Challenge.joins(:solutions)
                .joins('LEFT OUTER JOIN "hints" ON "hints"."challenge_id" = "challenges"."id"') 
                .joins('LEFT OUTER JOIN "answers" ON "answers"."challenge_id" = "challenges"."id" AND "answers"."user_id" = ' + current_user.id.to_s) 
                .joins('LEFT OUTER JOIN "challenge_categories" ON "challenge_categories"."challenge_id" = "challenges"."id"')
                .where(area_id: params[:area_id]) 
              
              #base_scope = Challenge.joins(:solutions).left_joins(:hints, :answers, :challenge_categories).where(area_id: params[:area_id])
              #area_challenges_scope = base_scope.where('answers.user_id': current_user.id).or(base_scope.where('answers.user_id': nil)).group('challenges.id')
              #long_enough_scope = area_challenges_scope.having('count(DISTINCT hints.id) <= ?', num_locations)
              #not_done_it_scope = long_enough_scope.having('count(DISTINCT answers.id) = ?', 0)
              
              @the_challenge = nil
              chosen_categories_scope = nil
              
              #TODO: add on difficulty filter
              
              if params[:category_ids] && params[:category_ids].size > 0
                begin
                  chosen_categories_scope = base_scope.where('challenge_categories.id IN (?)', params[:category_ids]).group('challenges.id').having('count(DISTINCT hints.id) <= ?', num_locations).having('count(DISTINCT answers.id) = ?', 0)
                  
                  #chosen_categories_scope = not_done_it_scope.where('challenge_categories.id IN (?)', params[:category_ids])
                  @the_challenge = chosen_categories_scope.order("RANDOM()").first
                rescue ActiveRecord::RecordNotFound
                  @the_challenge = nil
                end
              end
              
              if @the_challenge.nil?
                begin
                  not_done_it_scope = base_scope.group('challenges.id').having('count(DISTINCT hints.id) <= ?', num_locations).having('count(DISTINCT answers.id) = ?', 0)
                  
                  @the_challenge = not_done_it_scope.order("RANDOM()").first
                rescue ActiveRecord::RecordNotFound
                  @the_challenge = nil
                end
              end
              if @the_challenge.nil?
                begin
                  long_enough_scope = base_scope.group('challenges.id').having('count(DISTINCT hints.id) <= ?', num_locations)
                  @the_challenge = long_enough_scope.order("RANDOM()").first
                rescue ActiveRecord::RecordNotFound
                  @the_challenge = nil
                end
              end
              #Can't pick a challenge with more hints than custom traipse has locations
              #if @the_challenge.nil?
              #  begin
              #    area_challenges_scope = base_scope.where('answers.user_id': current_user.id).or(base_scope.where('answers.user_id': nil)).group('challenges.id')
              #    @the_challenge = area_challenges_scope.order("RANDOM()").first
              #  rescue ActiveRecord::RecordNotFound
              #    @the_challenge = nil
              #  end
              #end
              
              if !@the_challenge.nil?
                #create the custom traipse
                name = params[:name]
                if name.blank?
                  name = current_user.name.to_s + "'s Custom Traipse"
                end
                description = params[:description]
                if description.blank?
                  description = "generated on " + Time.now.strftime("%d %b %Y")
                end
                @custom_traipse = CustomTraipse.create(area_id: params[:area_id], user_id: current_user.id, challenge_id: @the_challenge.id, name: name, description: description, shared: false);
                @custom_traipse.location_ids=params[:location_ids]
              
                #TODO apply ordering info to location ids when adding them
                
                if @custom_traipse.save
                  @custom_traipse
                  #@the_challenge
                  #@locations
                else
                  failed_transaction
                end
              else
                custom_error(["No suitable challenge could be found to create your custom Traipse with..."])
              end
            else
              custom_error(["Only found " + num_locations_found + " of " + num_locations + " passed to create traipse with, aborting custom traipse creation!"])
            end
          else
            custom_error(["No location IDs passed to create custom traipse with!"])
          end
        else
          custom_error(["Area id " + params[:area_id] + " not found!"])
        end
      else
        custom_error(["No area id passed to create custom traipse within!"])
      end
    end
  end
  
  def share_custom_traipse
    params.permit!
    
    if params[:custom_traipse_id]
      #get custom traipse
      @custom_traipse = CustomTraipse.find(params[:custom_traipse_id])
      
      if(!@custom_traipse.nil?)
        if @custom_traipse.user_id == current_user.id
          @custom_traipse.shared = true
          if @custom_traipse.save
            render json: {success: true, message: 'Marked custom traipse id ' + params[:custom_traipse_id] + " as shared so that it can be retrieved by other users."}
          else
            failed_transaction
          end
        else
          custom_error(["Sorry, you don't have permission to access custom traipse " + params[:custom_traipse_id] + "!"])
        end
      else
        custom_error(["Custom traipse " + params[:custom_traipse_id] + " not found!"])
      end
    else
      custom_error(["No custom traipse id passed to share!"])
    end
  end
  
  def delete_custom_traipse
    params.permit!
    
    if params[:custom_traipse_id]
      #get custom traipse
      @custom_traipse = CustomTraipse.find(params[:custom_traipse_id])
      
      if(!@custom_traipse.nil?)
        if @custom_traipse.user_id == current_user.id
          if @custom_traipse.destroy
            render json: {success: true, message: 'Custom traipse id ' + params[:custom_traipse_id] + " deleted."}
          else
            failed_transaction
          end
        else
          custom_error(["Sorry, you don't have permission to access custom traipse " + params[:custom_traipse_id] + "!"])
        end
      else
        custom_error(["Custom traipse " + params[:custom_traipse_id] + " not found!"])
      end
    else
      custom_error(["No custom traipse id passed to share!"])
    end
  end

  private

  def handle_different_param_encodings
    if params[:ids].is_a?(Hash)
      params[:ids] = params[:ids].values
    end
  end
end
