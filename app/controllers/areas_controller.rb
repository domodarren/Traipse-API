class AreasController < ApplicationController
  before_action :set_area, only: [:show, :edit, :update, :destroy]
  before_action :require_admin_or_area_admin, only: [:edit, :update, :report]
  before_action :require_admin, only: [:create, :destroy]
  
  skip_before_action :authenticate_user!, only: [:leaderboard]

  def leaderboard
    @area = Area.find(params[:area_id])
    @user_areas = @area.user_areas.order(points: :desc).limit(50)
  end

  # "year" changed to 1 DAY because of query problems!
  def index
    @areas = Area.all.select("areas.*, count(DISTINCT answers_today.user_id) AS count_today, count(DISTINCT answers_this_week.user_id) AS count_this_week, count(DISTINCT answers_this_month.user_id) AS count_this_month, count(DISTINCT answers_this_year.user_id) AS count_this_year")
    .joins('LEFT JOIN area_locations ON area_locations.area_id=areas.id')
    .joins('LEFT JOIN location_challenges on location_challenges.location_id=area_locations.location_id')
    .joins('LEFT JOIN answers AS answers_today ON answers_today.challenge_id=location_challenges.challenge_id AND answers_today.updated_at > (NOW()::timestamp - interval \'1 day\')')
    .joins('LEFT JOIN answers AS answers_this_week ON answers_this_week.challenge_id=location_challenges.challenge_id AND answers_this_week.updated_at > (NOW()::timestamp - interval \'2 days\')')
    .joins('LEFT JOIN answers AS answers_this_month ON answers_this_month.challenge_id=location_challenges.challenge_id AND answers_this_month.updated_at > (NOW()::timestamp - interval \'28 days\')')
    .joins('LEFT JOIN answers AS answers_this_year ON answers_this_year.challenge_id=location_challenges.challenge_id AND answers_this_year.updated_at > (NOW()::timestamp - interval \'1 days\')')
    .order(name: :asc)
    .group('areas.id')
  end
    
  def report
    if (params[:id].blank?)
      redirect_to request.base_url + "/areas/", notice: 'No Area id passed to report on!'
    elsif (params[:start_date].blank?)
      redirect_to request.base_url + "/areas/" + params[id], notice: 'No start date passed to report from!'
    elsif (params[:end_date].blank?)
      redirect_to request.base_url + "/areas/" + params[id], notice: 'No end date passed to report to!'
    else
      logger.debug "Getting area data"
      @area = Area.reportObject(params[:id], params[:start_date], params[:end_date])
      logger.debug "Getting tours"
      @tours = Tour.areaReportObject(params[:id], params[:start_date], params[:end_date])
      logger.debug "Getting locations"
      @area_locations = AreaLocation.reportObject(params[:id], params[:start_date], params[:end_date])
      logger.debug "Generating report"
      @report_data = generate_report(params)
      logger.debug "Rendering"
      render xlsx: 'area_report_' + @report_data[:area_id].to_s, template: 'areas/report', filename: 'area_report_' + @report_data[:area_id].to_s + ".xlsx", disposition: 'inline'
      logger.debug "Done"
    end
  end

  # "year" changed to 1 DAY because of query problems!
  def show
    #ids = Location.near([@area.lat, @area.lng], @area.radius_miles).map(&:id) + AreaLocation.where('area_id = ?', @area.id).pluck(:location_id)
    #@locations = Location.where(id: ids.uniq).order(name: :asc)
    @locations = Location.select("count(DISTINCT answers_today.user_id) AS count_today, count(DISTINCT answers_this_week.user_id) AS count_this_week, count(DISTINCT answers_this_month.user_id) AS count_this_month, count(DISTINCT answers_this_year.user_id) AS count_this_year, locations.*")
    .joins(:area_locations)
    .joins('LEFT JOIN location_challenges on location_challenges.location_id=locations.id')
    .joins('LEFT JOIN answers AS answers_today ON answers_today.challenge_id=location_challenges.challenge_id AND answers_today.updated_at > (NOW()::timestamp - interval \'1 day\')')
    .joins('LEFT JOIN answers AS answers_this_week ON answers_this_week.challenge_id=location_challenges.challenge_id AND answers_this_week.updated_at > (NOW()::timestamp - interval \'7 days\')')
    .joins('LEFT JOIN answers AS answers_this_month ON answers_this_month.challenge_id=location_challenges.challenge_id AND answers_this_month.updated_at > (NOW()::timestamp - interval \'28 days\')')
    .joins('LEFT JOIN answers AS answers_this_year ON answers_this_year.challenge_id=location_challenges.challenge_id AND answers_this_year.updated_at > (NOW()::timestamp - interval \'1 days\')')
    .where('area_locations.area_id=?', @area.id)
    .group('locations.id')
    .order(name: :asc)
    
	# "year" changed to 1 DAY because of query problems!
    @tours = Tour.select("tours.*, count(DISTINCT answers_today.user_id) AS count_today, count(DISTINCT answers_this_week.user_id) AS count_this_week, count(DISTINCT answers_this_month.user_id) AS count_this_month, count(DISTINCT answers_this_year.user_id) AS count_this_year")
    .joins('LEFT JOIN tour_locations ON tour_locations.tour_id=tours.id')
    .joins('LEFT JOIN location_challenges on location_challenges.location_id=tour_locations.location_id')
    .joins('LEFT JOIN answers AS answers_today ON answers_today.challenge_id=location_challenges.challenge_id AND answers_today.updated_at > (NOW()::timestamp - interval \'1 day\')')
    .joins('LEFT JOIN answers AS answers_this_week ON answers_this_week.challenge_id=location_challenges.challenge_id AND answers_this_week.updated_at > (NOW()::timestamp - interval \'7 days\')')
    .joins('LEFT JOIN answers AS answers_this_month ON answers_this_month.challenge_id=location_challenges.challenge_id AND answers_this_month.updated_at > (NOW()::timestamp - interval \'28 days\')')
    .joins('LEFT JOIN answers AS answers_this_year ON answers_this_year.challenge_id=location_challenges.challenge_id AND answers_this_year.updated_at > (NOW()::timestamp - interval \'1 days\')')
    .where('area_id=?', @area.id)
    .group('tours.id')
    .order(name: :asc)
    
    
    @geofenced_notifications = GeofencedNotification.includes(:location).where('area_id=?', @area.id)
    @push_notifications = PushNotification.includes(:push_notification_instances).where('area_id=?', @area.id)
    @challenges = Challenge.includes(:hints, :solutions).where('area_id=?', @area.id)
    
	# "year" changed to 1 DAY because of query problems!
    @area = Area.select("areas.*, count(DISTINCT answers_today.user_id) AS count_today, count(DISTINCT answers_this_week.user_id) AS count_this_week, count(DISTINCT answers_this_month.user_id) AS count_this_month, count(DISTINCT answers_this_year.user_id) AS count_this_year")
    .joins('LEFT JOIN area_locations ON area_locations.area_id=areas.id')
    .joins('LEFT JOIN location_challenges on location_challenges.location_id=area_locations.location_id')
    .joins('LEFT JOIN answers AS answers_today ON answers_today.challenge_id=location_challenges.challenge_id AND answers_today.updated_at > (NOW()::timestamp - interval \'1 day\')')
    .joins('LEFT JOIN answers AS answers_this_week ON answers_this_week.challenge_id=location_challenges.challenge_id AND answers_this_week.updated_at > (NOW()::timestamp - interval \'7 days\')')
    .joins('LEFT JOIN answers AS answers_this_month ON answers_this_month.challenge_id=location_challenges.challenge_id AND answers_this_month.updated_at > (NOW()::timestamp - interval \'28 days\')')
    .joins('LEFT JOIN answers AS answers_this_year ON answers_this_year.challenge_id=location_challenges.challenge_id AND answers_this_year.updated_at > (NOW()::timestamp - interval \'1 days\')')
    .group('areas.id')
    .order(name: :asc)
    .find(params[:id])
    
  end

  def new
    @area = Area.new
    @area.tours.build
  end

  def edit
    #ids = Location.near([@area.lat, @area.lng], @area.radius_miles).map(&:id) + AreaLocation.where('area_id = ?', @area.id).pluck(:location_id)
    #@locations = Location.where(id: ids.uniq).order(name: :asc)
    #@tours = Tour.joins(:tour_locations).where(tour_locations: {location_id: ids}).distinct.order(name: :asc)
    @area = Area.includes({:area_locations => :location}, :tours, :challenges).where(id: @area.id).order('tours.name ASC, locations.name ASC').find(params[:id])
    #@area_locations = AreaLocation.include(:location).where(area_id: @area.id, included: true)
    #@tours = Tour.where(area_id: @area.id).order(name: :asc)
    
    active_scope = Answer.joins(:challenge => {:location_challenges => {:location => :area_locations}}).where("area_locations.area_id = ?", @area.id)
    now = Date.today
    @active_year = active_scope.where("answers.updated_at > ?", (now - 365)).count("DISTINCT answers.user_id")
    @active_month = active_scope.where("answers.updated_at > ?", (now - 30)).count("DISTINCT answers.user_id")
    @active_week = active_scope.where("answers.updated_at > ?", (now - 7)).count("DISTINCT answers.user_id")
    @active_day = active_scope.where("answers.updated_at > ?", (now - 1)).count("DISTINCT answers.user_id")
    
  end

  def create
    @area = Area.new(area_params)

    respond_to do |format|
      if @area.save
        format.html { redirect_to @area, notice: 'Area was successfully created.' }
        format.json { render :show, status: :created, area: @area }
      else
        format.html { render :new }
        format.json { render json: @area.errors, status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if @area.update_attributes(area_params)
        format.html { redirect_to @area, notice: 'Area was successfully updated.' }
        format.json { render :show, status: :ok, area: @area }
      else
        format.html { render :edit }
        format.json { render json: @area.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @area.destroy
    respond_to do |format|
      format.html { redirect_to areas_url, notice: 'Area was successfully destroyed.' }
      format.json { head :no_content }
    end
  end

  private
    def set_area
      @area = Area.find(params[:id])
    end

    def area_params
      params.require(:area).permit!
    end
    
    def generate_report(params)
      @report_data = {
        start_date: params[:start_date],
        end_date: params[:end_date],
        area_id: params[:id],
        name: @area.name,
        
        users_active: @area.users_active,
        users_attempted_locs: @area.users_attempted_locs,
        correct_locs: @area.correct_locs,
        attempted_tour_challenge: @area.attempted_tour_challenge,
        tour_challenge_correct: @area.tour_challenge_correct,
        
        created_at: @area.created_at,
        updated_at: @area.updated_at,
        
        intro_text: @area.intro_text,
        intro_image: @area.intro_image.url(:large),
        intro_url: @area.url,
        
        lat: @area.lat,
        lng: @area.lng,
        radius_miles: @area.radius_miles,
        
        num_tours: @tours.pluck(:id).size,
        num_stops: @area_locations.pluck(:id).size
      }
    end
end
