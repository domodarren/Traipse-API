class LocationsController < ApplicationController
  helper_method :sort_column, :sort_direction, :the_query
  before_action :set_location, only: [:show, :edit, :update, :destroy]
  before_action :check_location_admin_rights, only: [:show, :edit, :update, :destroy, :report] #TODO: owning user should be able to show/edit/update/destroy

  def sort_column
    Location.column_names.include?(params[:sort]) ? params[:sort] : "name"
  end
  
  def sort_direction
    %w[asc desc].include?(params[:direction]) ? params[:direction] : "asc"
  end
  
  def the_query
    params[:search].blank? ? nil : params[:search]
  end
  
  def index
    @locations = Location.all.order(sort_column + " " + sort_direction).paginate(:page => params[:page], :per_page => 50)
    @user_locations = Location.where(:user_id => current_user.id).load
  end
  
  def report
    if (params[:id].blank?)
      redirect_to request.base_url + "/locations/", notice: 'No Location id passed to report on!'
    elsif (params[:start_date].blank?)
      redirect_to request.base_url + "/locations/" + params[id], notice: 'No start date passed to report from!'
    elsif (params[:end_date].blank?)
      redirect_to request.base_url + "/locations/" + params[id], notice: 'No end date passed to report to!'
    elsif @admin_rights
      logger.debug "Getting location data"
      @location = Location.reportObject(params[:id], params[:start_date], params[:end_date])
      @location_challenges = LocationChallenge.reportObject(params[:id], params[:start_date], params[:end_date])
      @location_tours = TourLocation.includes(:tour).where(location_id: params[:id])
      logger.debug "Generating report"
      @report_data = generate_report(params)
      
      logger.debug "Rendering"
      render xlsx: 'location_report_' + @report_data[:location_id].to_s, template: 'locations/report', filename: 'location_report_' + @report_data[:location_id].to_s + ".xlsx", disposition: 'inline'
      logger.debug "Done"
    else
      redirect_to request.base_url + "/content/location/" + params[:id].to_s
    end
  end

  #def search
  #  conditions = []
  #
  #  if params[:search].present?
  #    conditions << { query_string: {
  #      default_field: '_all', query: params[:search].downcase }
  #    }
  #  end
  #
  #  @locations = Location.search(
  #    query: { bool: { must: conditions } }
  #  ).records
  #
  #  render template: 'locations/index'
  #end

  def search
    #CREATE INDEX location_txt_idx ON locations USING GIN (to_tsvector('english', (address || ' ' || name || ' ' || description || ' ' || notes)));
    #SELECT * FROM locations
    #WHERE to_tsvector('english', (address || ' ' || name || ' ' || description || ' ' || notes)) @@ plainto_tsquery('english','church sampson');

    if (!the_query.nil?)
      @locations = Location.all.where('to_tsvector(\'english\', (COALESCE(address, \'\') || \' \' || COALESCE(name, \'\') || \' \' || COALESCE(description, \'\') || \' \' || COALESCE(notes, \'\'))) @@ plainto_tsquery(\'english\',?)', the_query).order(sort_column + " " + sort_direction).paginate(:page => params[:page], :per_page => 50);
    else 
      @locations = Location.all.order(sort_column + " " + sort_direction).paginate(:page => params[:page], :per_page => 50);
    end
    @user_locations = Location.where(:user_id => current_user.id).load

    render template: 'locations/index'
  end

  def show
    if @admin_rights
      @location = Location.select("count(DISTINCT answers_today.user_id) AS count_today, count(DISTINCT answers_this_week.user_id) AS count_this_week, count(DISTINCT answers_this_month.user_id) AS count_this_month, count(DISTINCT answers_this_year.user_id) AS count_this_year, locations.*")
      .joins('LEFT JOIN location_challenges on location_challenges.location_id=locations.id')
      .joins('LEFT JOIN answers AS answers_today ON answers_today.challenge_id=location_challenges.challenge_id AND answers_today.updated_at > (NOW()::timestamp - interval \'1 day\')')
      .joins('LEFT JOIN answers AS answers_this_week ON answers_this_week.challenge_id=location_challenges.challenge_id AND answers_this_week.updated_at > (NOW()::timestamp - interval \'7 days\')')
      .joins('LEFT JOIN answers AS answers_this_month ON answers_this_month.challenge_id=location_challenges.challenge_id AND answers_this_month.updated_at > (NOW()::timestamp - interval \'28 days\')')
      .joins('LEFT JOIN answers AS answers_this_year ON answers_this_year.challenge_id=location_challenges.challenge_id AND answers_this_year.updated_at > (NOW()::timestamp - interval \'365 days\')')
      .includes(:challenges,:availabilities)
      .group('locations.id')
      .find(params[:id])
    
    else
      redirect_to request.base_url + "/content/location/" + params[:id].to_s
    end
  end

  def new
    @location = Location.new
  end

  def edit
    if @admin_rights
      @location = Location.includes(:location_challenges, :challenges, :availabilities).find(params[:id])
    else
      redirect_to request.base_url + "/content/location/" + params[:id].to_s
    end
  end

  def create
    @location = Location.new(location_params)
    @location.user_id = current_user.id
    if @admin_rights == "area_admin" ||  @admin_rights == "traipse_admin"
      @location.user_created = false
    else
      @location.user_created = true
    end
    
    ##add location to all relevant areas
    #@near_areas = Area.near([@location.lat, @location.lng], 100)
    #@near_areas.each do |a|
    #  if a.radius_miles >= a.distance
    #    a.locations<<@location
    #  end
    #end


    respond_to do |format|
      if @location.save
        format.html { redirect_to @location, notice: 'Location was successfully created.' }
        format.json { render :show, status: :created, location: @location }
      else
        format.html { render :new }
        format.json { render json: @location.errors, status: :unprocessable_entity }
      end
    end
  end

  def update
    if @admin_rights
      respond_to do |format|
        if @location.update(location_params)
          format.html { redirect_to @location, notice: 'Location was successfully updated.' }
          format.json { render :show, status: :ok, location: @location }
        else
          format.html { render :edit }
          format.json { render json: @location.errors, status: :unprocessable_entity }
        end
      end
    else
      redirect_to request.base_url + "/content/location/" + params[:id].to_s
    end
  end

  def destroy
    if @admin_rights
      @location.destroy
      respond_to do |format|
        format.html { redirect_to locations_url, notice: 'Location was successfully destroyed.' }
        format.json { head :no_content }
      end
    else
      redirect_to request.base_url + "/content/location/" + params[:id].to_s
    end
  end

  private
    def set_location
      @location = Location.includes(:location_challenges, :challenges, :availabilities).find(params[:id])
    end
    
    def generate_report(params)
      @report_data = {
        start_date: params[:start_date],
        end_date: params[:end_date],
        area_names: @location.areas.pluck(:name).to_sentence,
        tour_names: @location.tours.pluck(:name).to_sentence,
        location_id: @location.id,
        name: @location.name,
        address: @location.address,
        lat: @location.lat,
        lng: @location.lng,
        
        users_attempted_locs: @location.users_attempted_locs,
        correct_locs: @location.correct_locs,
        
        created_at: @location.created_at,
        updated_at: @location.updated_at,
        description: @location.description,
        
        has_availability: (@location.availabilities.size() > 0),
        disabled: @location.disabled,
        notes: @location.notes,
        tweet:  @location.twitter,
        image_url: @location.picture.url(:large),
        
        num_challenges: @location_challenges.pluck(:id).size,
        num_tours: @location_tours.pluck(:id).size
      }
    end
    
    
    def location_params
      rights = check_location_admin_rights

      if rights == "owner"
        out = params.require(:location).permit(
          :_destroy, :id, :lat, :lng, :address, :name, :description, :notes, :picture, :remove_picture, :position, :twitter, :completed_picture, :remove_completed_picture, :disabled, :geofence, :audio, :remove_audio, :youtube, 
          availabilities_attributes:
            [:id, :week_day, :start_time, :end_time, :_destroy],
          gallery_images_attributes:
            [:id, :image, :location_id, :_destroy],
          location_challenges_attributes:
            [:id, :primary, :tour_id, :_destroy,
              challenge_attributes:
                [ :id,
                  :question,
                  :success_text,
                  :difficulty,
                  :disabled,
                  :challenge_type,
                  :image,
                  :remove_image,
                  :audio,
                  :remove_audio,
                  :youtube,
                  :interior,
                  :_destroy,
                  solutions_attributes:
                    [:id, :correct, :order, :text, :image, :remove_image, :_destroy],
                  hints_attributes:
                    [:id, :body, :bonus, :image, :remove_image, :audio, :remove_audio, :youtube, :order, :_destroy],
                  challenge_categories_attributes:
                    [ :id, :category_id, :challenge_id, :_destroy]
                ]])
      elsif (rights)
        out = params.require(:location).permit(
          :_destroy, :id, :lat, :lng, :address, :name, :description, :notes, :picture, :remove_picture, :position, :twitter, :completed_picture, :remove_completed_picture, :disabled, :reward_points, :geofence, :audio, :remove_audio, :youtube,
          area_locations_attributes:
            [:id, :approved, :_destroy],
          availabilities_attributes:
            [:id, :week_day, :start_time, :end_time, :_destroy],
          gallery_images_attributes:
            [:id, :image, :location_id, :_destroy],
          location_challenges_attributes:
            [:id, :primary, :tour_id, :_destroy,
              challenge_attributes:
                [
                  :id,
                  :question,
                  :success_text,
                  :difficulty,
                  :disabled,
                  :challenge_type,
                  :image,
                  :remove_image,
                  :audio,
                  :remove_audio,
                  :youtube,
                  :interior,
                  :_destroy,
                  solutions_attributes:
                    [:id, :correct, :order, :text, :image, :remove_image, :_destroy],
                  hints_attributes:
                    [:id, :body, :bonus, :image, :remove_image, :audio, :remove_audio, :youtube, :order, :_destroy],
                  challenge_categories_attributes:
                    [ :id, :category_id, :challenge_id, :_destroy]
                ]])
      else
        out = params.reject!
      end
      out
    end

    #def require_admin_locations #TODO: owning user should be able to show/edit/update/destroy so need to up
    #  if !current_user.admin || !current_user.traipse_admin
    #    redirect_to locations_path
    #  end
    #end
    
    def check_location_admin_rights() #
      if current_user.traipse_admin
        @admin_rights = "traipse_admin"
      elsif !@location || (@location && current_user.id == @location.user_id)
        @admin_rights = "owner"
      else
        #rails intersection of two arrays using &
        if (@location && (current_user.administrated_area_ids & @location.area_ids).any?) || current_user.administrated_area_ids.count > 0
          @admin_rights = "area_admin"
        else
          @admin_rights = false
        end
      end
    end
end
