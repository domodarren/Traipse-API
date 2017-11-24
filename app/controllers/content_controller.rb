class ContentController < ApplicationController
  skip_before_action :authenticate_user!
  before_action :check_admin_rights, only: [:index]

  def index
    if current_user
      if @admin_rights
        redirect_to '/areas'
      else
        @locations = Location.where('user_id = ?', current_user.id)
        @tours = Tour.where('user_id = ?', current_user.id)
      end
    else
      
      
    end
  end

  
  
  
  def location
    @location = Location.includes(:location_challenges, :challenges, :availabilities).where(disabled: false).find(params[:id])
    @tours = @location.tours.where(disabled: false, approved: true)
    
    @title = @location.name
    
    @og_type = "place"
    
    @og_url = request.base_url + "/content/location/" + @location.id.to_s
    @og_title = @location.name
    @og_description = @location.description
    @og_image = @location.picture.url(:large)
    @og_lat = @location.lat
    @og_lng = @location.lng
  end

  def area
    @area = Area.find(params[:id])
    @locations = Location.joins(:area_locations).where('area_locations.area_id': params[:id], 'area_locations.approved': true, disabled: false).order(name: :asc)
    @tours = Tour.where(area_id: params[:id], disabled: false, approved: true).order(name: :asc)
    @title = @area.name
    
    @og_type = "place"
    @og_url = request.base_url + "/content/area/" + @area.id.to_s
    @og_title = @area.name
    @og_description = @area.intro_text
    @og_image = @area.intro_image.url(:large)
    @og_lat = @area.lat
    @og_lng = @area.lng
  end

  def tour
    @tour = Tour.includes({:tour_locations => :location}, :area).where('locations.disabled': false, disabled: false, approved: true).order('tour_locations.order ASC').find(params[:id])
    
    if @tour.area_id?
      @title = @tour.area.name + " - " + @tour.name
    else
      @title = @tour.name
    end
    @area_url = "/content/area/" + @tour.area_id.to_s
    
    @og_type = "place"
    @og_url = request.base_url + "/content/tour/" + @tour.id.to_s
    @og_title = @tour.name
    @og_description = @tour.description
    @og_image = @tour.picture.url(:large)
    
    @start_loc = @tour.tour_locations.order(:order).first.location
    
    @og_lat = @start_loc.lat
    @og_lng = @start_loc.lng
  end
  
  def custom_traipse
    @custom_traipse = CustomTraipse.includes({:custom_traipse_locations => :location}, :area).where('locations.disabled': false, shared: true).find(params[:id])
    
    if !@custom_traipse.area.nil?
      @title = @custom_traipse.area.name + " - " + @custom_traipse.name.to_s
    else
      @title = @custom_traipse.name
    end
    @area_url = "/content/area/" + @custom_traipse.area_id.to_s
    
    @og_type = "place"
    @og_url = request.base_url + "/content/custom_traipse/" + @custom_traipse.id.to_s
    @og_title = @custom_traipse.name
    @og_description = @custom_traipse.description
    
    @start_loc = @custom_traipse.custom_traipse_locations.order(:order).first.location
    
    @og_lat = @start_loc.lat
    @og_lng = @start_loc.lng
  end
  #
  #def index
  #  @users = User.order(sort_column + " " + sort_direction).paginate(:page => params[:page], :per_page => 50)
  #end
  #
  #def show
  #end

  def leaderboard
    
    if params[:area_id]
      
      @area = Area.find(params[:area_id])
      @user_areas = UserArea.select(:user_id, :points, "users.name", "rank() OVER (ORDER BY points DESC) AS rank", "false AS highlight").joins(:user).where({area_id: @area.id}).order(points: :desc).limit(50)

      if params[:user_id]
        user_id = params[:user_id].to_i
        @user_areas.each do |auserarea|
          if auserarea.user_id == user_id
            auserarea.highlight = true
          end
        end
        
      elsif !@user_areas[0].nil?
        @user_areas[0].highlight = true
      end
      
      @title = "Leaderboard: " + @area.name
      @subtitle = @area.name
      #@og_type = "place" #don't pass a type so it gets website
      @og_url = request.base_url + "/content/leaderboard/" + @area.id.to_s
      @og_title = "Traipse " + @title
      @og_description = @area.intro_text
      @og_image = @area.intro_image.url(:large)
      
    else

      @users = User.select(:id, :total_points, :name, "rank() OVER (ORDER BY total_points DESC) AS rank", "false AS highlight").order(total_points: :desc).limit(50)
      if params[:user_id]
        user_id = params[:user_id].to_i
        @users.each do |auser|
          if auser.id == user_id
            auser.highlight = true
          end
        end
      else
        @users[0].highlight = true
      end
    
      
      
      @title = "Overall Leaderboard"
      @subtitle = "Overall"
      #@og_type = "place" #don't pass a type so it gets website
      @og_url = request.base_url + "/content/leaderboard"
      @og_title = "Traipse " + @title
    end
    
  end
  
  private
    def check_admin_rights 
      if current_user
        if current_user.traipse_admin
          @admin_rights = "traipse_admin"
        elsif current_user.administrated_areas.count > 0
          @admin_rights = "area_admin"
        else
          @admin_rights = false
        end
      else
        @admin_rights = false
      end
    end

end
