class ToursController < ApplicationController
  before_action :set_tour, only: [:edit, :update, :destroy]
  #before_action :require_admin, only: [:destroy]
  before_action :check_tour_admin_rights, only: [:new, :show, :edit, :update, :destroy, :report]
  
  helper_method :sort_column, :sort_direction, :the_query

  def sort_column
    Tour.column_names.include?(params[:sort]) || params[:sort] == "areas.name"  ? params[:sort] : "name"
  end
  
  def sort_direction
    %w[asc desc].include?(params[:direction]) ? params[:direction] : "asc"
  end
  
  def the_query
    params[:search].blank? ? nil : params[:search]
  end
  
  def index
    @tours = Tour.includes({:tour_locations => :location}, :area).all.order(sort_column + " " + sort_direction).paginate(:page => params[:page], :per_page => 50);
  end
  
  def report
    if (params[:id].blank?)
      redirect_to request.base_url + "/tours/", notice: 'No Tour id passed to report on!'
    elsif (params[:start_date].blank?)
      redirect_to request.base_url + "/tours/" + params[id], notice: 'No start date passed to report from!'
    elsif (params[:end_date].blank?)
      redirect_to request.base_url + "/tours/" + params[id], notice: 'No end date passed to report to!'
    elsif @admin_rights
      logger.debug "Getting tour data"
      @tour = Tour.reportObject(params[:id], params[:start_date], params[:end_date])
      logger.debug "Getting tour locations"
      @tour_locations = TourLocation.reportObject(params[:id], params[:start_date], params[:end_date])
      logger.debug "Generating report"
      @report_data = generate_report(params)
      logger.debug "Rendering"
      render xlsx: 'tour_report_' + @report_data[:tour_id].to_s, template: 'tours/report', filename: 'tour_report_' + @report_data[:tour_id].to_s + ".xlsx", disposition: 'inline'
      logger.debug "Done"
    else
      redirect_to request.base_url + "/content/tour/" + params[:id].to_s
    end
  end

  def show
    if @admin_rights
      @tour = Tour.select("tours.*, count(DISTINCT answers_today.user_id) AS count_today, count(DISTINCT answers_this_week.user_id) AS count_this_week, count(DISTINCT answers_this_month.user_id) AS count_this_month, count(DISTINCT answers_this_year.user_id) AS count_this_year")
      .joins('LEFT JOIN tour_locations ON tour_locations.tour_id=tours.id')
      .joins('LEFT JOIN location_challenges on location_challenges.location_id=tour_locations.location_id')
      .joins('LEFT JOIN answers AS answers_today ON answers_today.challenge_id=location_challenges.challenge_id AND answers_today.updated_at > (NOW()::timestamp - interval \'1 day\')')
      .joins('LEFT JOIN answers AS answers_this_week ON answers_this_week.challenge_id=location_challenges.challenge_id AND answers_this_week.updated_at > (NOW()::timestamp - interval \'7 days\')')
      .joins('LEFT JOIN answers AS answers_this_month ON answers_this_month.challenge_id=location_challenges.challenge_id AND answers_this_month.updated_at > (NOW()::timestamp - interval \'28 days\')')
      .joins('LEFT JOIN answers AS answers_this_year ON answers_this_year.challenge_id=location_challenges.challenge_id AND answers_this_year.updated_at > (NOW()::timestamp - interval \'365 days\')')
      .group('tours.id')
      .find(params[:id])
      
      @tour_locations = TourLocation.select("tour_locations.*, locations.*, count(DISTINCT answers_today.user_id) AS count_today, count(DISTINCT answers_this_week.user_id) AS count_this_week, count(DISTINCT answers_this_month.user_id) AS count_this_month, count(DISTINCT answers_this_year.user_id) AS count_this_year")
      .joins('JOIN locations on locations.id=tour_locations.location_id')
      .joins('LEFT JOIN location_challenges on location_challenges.location_id=locations.id')
      .joins('LEFT JOIN answers AS answers_today ON answers_today.challenge_id=location_challenges.challenge_id AND answers_today.updated_at > (NOW()::timestamp - interval \'1 day\')')
      .joins('LEFT JOIN answers AS answers_this_week ON answers_this_week.challenge_id=location_challenges.challenge_id AND answers_this_week.updated_at > (NOW()::timestamp - interval \'7 days\')')
      .joins('LEFT JOIN answers AS answers_this_month ON answers_this_month.challenge_id=location_challenges.challenge_id AND answers_this_month.updated_at > (NOW()::timestamp - interval \'28 days\')')
      .joins('LEFT JOIN answers AS answers_this_year ON answers_this_year.challenge_id=location_challenges.challenge_id AND answers_this_year.updated_at > (NOW()::timestamp - interval \'365 days\')')
      .includes(:location)
      .where('tour_locations.tour_id=?', params[:id])
      .group('tour_locations.id, locations.id')
      .order('tour_locations.order ASC')
      
      
    else
      redirect_to request.base_url + "/content/tour/" + params[:id].to_s
    end
  end

  def new
    @tour = Tour.new
    #@tour.tour_locations.build
    @tour.tour_challenge = TourChallenge.new
  end

  def edit
    if @admin_rights
      @tour = Tour.includes({:tour_locations => :location}, :area).order('tour_locations.order ASC').find(params[:id])
    else
      redirect_to request.base_url + "/content/tour/" + params[:id].to_s
    end
  end

  def search
    #CREATE INDEX tour_txt_idx ON tours USING GIN (to_tsvector('english', (name || ' ' || description || ' ' || sponsor_text)));
    #SELECT * FROM tours
    #WHERE to_tsvector('english', (name || ' ' || description || ' ' || sponsor_text)) @@ plainto_tsquery('english','families downtown');

    if (!the_query.nil?)
      @tours = Tour.all.includes({:tour_locations => :location}, :area).where('to_tsvector(\'english\', (COALESCE(tours.name, \'\') || \' \' || COALESCE(tours.description, \'\') || \' \' || COALESCE(tours.sponsor_text, \'\'))) @@ plainto_tsquery(\'english\',?)', params[:search]).order(sort_column + " " + sort_direction).paginate(:page => params[:page], :per_page => 50);
    else 
      @tours = Tour.all.includes({:tour_locations => :location}, :area).paginate(:page => params[:page]);
    end

    render template: 'tours/index'
  end

  def create
    @tour = Tour.new(tour_params)
    @tour.user_id = current_user.id

    if @admin_rights == "area_admin" ||  @admin_rights == "traipse_admin"
      @tour.user_created = false
    else
      @tour.user_created = true
    end

    respond_to do |format|
      if @tour.save
        format.html { redirect_to @tour, notice: 'Tour was successfully created.' }
        format.json { render :show, status: :created, tour: @tour }
      else
        format.html { render :new }
        format.json { render json: @tour.errors, status: :unprocessable_entity }
      end
    end
  end

  def update
    if @admin_rights
      respond_to do |format|
        prms = tour_params.dup
        Array(prms[:locations_attributes]).each do |id, loc_attrs|
          if prms[:location_ids].exclude? loc_attrs[:id]
            prms[:locations_attributes].delete(id)
          end
        end
  
        if @tour.update_attributes(prms)
          format.html { redirect_to @tour, notice: 'Tour was successfully updated.' }
          format.json { render :show, status: :ok, tour: @tour }
        else
          format.html { render :edit }
          format.json { render json: @tour.errors, status: :unprocessable_entity }
        end
      end
    else
      redirect_to request.base_url + "/content/tour/" + params[:id].to_s
    end
  end

  def destroy
    if @admin_rights
      @tour.destroy
      respond_to do |format|
        format.html { redirect_to tours_url, notice: 'Tour was successfully destroyed.' }
        format.json { head :no_content }
      end
    else
      redirect_to request.base_url + "/content/tour/" + params[:id].to_s
    end
  end

  private
  
    def generate_report(params)
      @report_data = {
        start_date: params[:start_date],
        end_date: params[:end_date],
        area_id: @tour.area_id,
        area_name: @tour.area.name,
        tour_id: @tour.id,
        name: @tour.name,
        
        users_active: @tour.users_active,
        users_attempted_locs: @tour.users_attempted_locs,
        correct_locs: @tour.correct_locs,
        attempted_tour_challenge: @tour.attempted_tour_challenge,
        tour_challenge_correct: @tour.tour_challenge_correct,
        
        created_at: @tour.created_at,
        updated_at: @tour.updated_at,
        description: @tour.description,
        duration: @tour.duration,
        disabled: @tour.disabled,
        image_url: @tour.picture.url(:large),
        tweet: @tour.twitter,
        sponsor: @tour.sponsor_name,
        
        challenge_type: @tour.challenge.challenge_type,
        challenge_text: @tour.challenge.question,
        challenge_difficulty: @tour.challenge.difficulty,
        challenge_success_text: @tour.challenge.success_text,
        challenge_success_text: @tour.challenge.success_text,
        
        num_stops: @tour_locations.pluck(:id).size

      }
    end
    
    def set_tour
      @tour = Tour.find(params[:id])
    end

    def tour_params
      rights = check_tour_admin_rights

      if rights == "owner"
        out = params.require(:tour).permit([
          :_destroy, :id, :name, :description, :duration, :picture, :remove_picture, :area_id, :twitter,
          :approved,
          :disabled,
          tour_locations_attributes: [:id, :tour_id, :location_id, :order, :_destroy,
            location_attributes: [
              :_destroy, :id, :lat, :lng, :address, :name, :description, :notes, :picture, :remove_picture, :position, :twitter, :completed_picture, :remove_completed_picture, :disabled, :geofence, :audio, :remove_audio, :youtube,
              availabilities_attributes:
                [:id, :week_day, :start_time, :end_time, :_destroy],
              gallery_images_attributes:
                [:id, :image, :location_id, :_destroy],
              location_challenges_attributes:
                [:id, :primary, :tour_id, :_destroy,
                  challenge_attributes:  [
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
                      [:id, :body, :bonus, :image, :audio, :remove_audio, :youtube, :order, :_destroy],
                    challenge_categories_attributes:
                      [ :id, :category_id, :challenge_id, :_destroy]
                  ]
                ]                                                                
              ]
            ],
          tour_challenge_attributes:
            [:id, :tour_id, :challenge_id, challenge_attributes:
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
                solutions_attributes:
                  [:id, :correct, :order, :text, :image, :remove_image, :_destroy],
                hints_attributes:
                  [:id, :body, :bonus, :image, :audio, :remove_audio, :youtube, :order, :_destroy],
                challenge_categories_attributes:
                  [ :id, :category_id, :challenge_id, :_destroy]
                  
              ]
            ]
        ]
      )
      elsif (rights)
        out = params.require(:tour).permit([
          :_destroy, :id, :name, :description, :duration, :picture, :remove_picture, :area_id, :twitter,
          :sponsor_splash_picture, :remove_sponsor_splash_picture, :sponsor_picture, :remove_sponsor_picture,
          :sponsor_text, :sponsor_bg_color, :sponsor_name, :sponsor_text_color, :reward_points, :sponsor_url, :approved,
          :disabled,
          tour_locations_attributes: [:id, :tour_id, :location_id, :order, :_destroy,
            location_attributes: [
              :_destroy, :id, :lat, :lng, :address, :name, :description, :notes, :picture, :remove_picture, :position, :twitter, :completed_picture, :remove_completed_picture, :disabled, :reward_points, :geofence, :audio, :remove_audio, :youtube,
              area_locations_attributes:
                [:id, :approved, :_destroy],
              availabilities_attributes:
                [:id, :week_day, :start_time, :end_time, :_destroy],
              gallery_images_attributes:
                [:id, :image, :location_id, :_destroy],
              location_challenges_attributes:
                [:id, :primary, :tour_id, :_destroy,
                  challenge_attributes:  [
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
                  ]
                ]                                                                
              ]
            ],
          tour_challenge_attributes:
            [:id, :tour_id, :challenge_id, challenge_attributes:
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
                solutions_attributes:
                  [:id, :correct, :order, :text, :image, :remove_image, :_destroy],
                hints_attributes:
                  [:id, :body, :bonus, :image, :remove_image, :audio, :remove_audio, :youtube, :order, :_destroy],
                challenge_categories_attributes:
                  [ :id, :category_id, :challenge_id, :_destroy]
              ]
            ]
          ]
        )
      else
        out = params.reject!
      end
      out
    end
    
    def check_tour_admin_rights #
      if current_user.traipse_admin
        @admin_rights = "traipse_admin"
      elsif @tour && @tour.area_id && current_user.administrated_areas.exists?(@tour.area_id)
        @admin_rights = "area_admin"
      elsif !@tour || current_user.id == @tour.user_id
        @admin_rights = "owner"
      else
        @admin_rights = false
      end
    end
end
