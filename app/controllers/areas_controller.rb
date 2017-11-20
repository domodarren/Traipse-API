class AreasController < ApplicationController
  before_action :set_area, only: [:show, :edit, :update, :destroy]
  before_action :require_admin_or_area_admin, only: [:edit, :update]
  before_action :require_admin, only: [:create, :destroy]
  
  skip_before_action :authenticate_user!, only: [:leaderboard]

  def leaderboard
    @area = Area.find(params[:area_id])
    @user_areas = @area.user_areas.order(points: :desc).limit(50)
  end

  def index
    @areas = Area.all
  end

  def show
    #ids = Location.near([@area.lat, @area.lng], @area.radius_miles).map(&:id) + AreaLocation.where('area_id = ?', @area.id).pluck(:location_id)
    #@locations = Location.where(id: ids.uniq).order(name: :asc)
    @locations = Location.joins(:area_locations).includes(:area_locations).where('area_locations.area_id=?', @area.id).order(name: :asc)
    @tours = Tour.where('area_id =?', @area.id).order(name: :asc)
    @geofenced_notifications = GeofencedNotification.includes(:location).where('area_id=?', @area.id)
    @push_notifications = PushNotification.includes(:push_notification_instances).where('area_id=?', @area.id)
    @challenges = Challenge.includes(:hints, :solutions).where('area_id=?', @area.id)
    
    active_scope = Answer.joins(:challenge => {:location_challenges => {:location => :area_locations}}).where("area_locations.area_id = ?", @area.id)
    now = Date.today
    @active_year = active_scope.where("answers.updated_at > ?", (now - 365)).count("DISTINCT answers.user_id")
    @active_month = active_scope.where("answers.updated_at > ?", (now - 30)).count("DISTINCT answers.user_id")
    @active_week = active_scope.where("answers.updated_at > ?", (now - 7)).count("DISTINCT answers.user_id")
    @active_day = active_scope.where("answers.updated_at > ?", (now - 1)).count("DISTINCT answers.user_id")
    
    #    SELECT DISTINCT a.user_id AS user_id 
#		FROM answers a 
#		JOIN challenges c ON a.challenge_id=c.id
#		JOIN location_challenges lc ON c.id=lc.challenge_id
#		JOIN area_locations al ON al.location_id=lc.location_id
#		WHERE al.area_id=1 AND a.updated_at >= '2017-01-01'
  end

  def new
    @area = Area.new
    @area.tours.build
  end

  def edit
    #ids = Location.near([@area.lat, @area.lng], @area.radius_miles).map(&:id) + AreaLocation.where('area_id = ?', @area.id).pluck(:location_id)
    #@locations = Location.where(id: ids.uniq).order(name: :asc)
    #@tours = Tour.joins(:tour_locations).where(tour_locations: {location_id: ids}).distinct.order(name: :asc)
    @area = Area.includes({:area_locations => :location}, :tours, :challenges).where(id: @area.id).find(params[:id])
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
end
