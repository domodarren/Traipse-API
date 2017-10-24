class ContentController < ApplicationController
  skip_before_action :authenticate_user!

  def location
    @location = Location.includes(:location_challenges, :challenges, :availabilities).find(params[:id])
    
    @og_type = "place:location"
    @og_url = "https://content.traipse.co/content/location/" + @location.id.to_s
    @og_title = @location.name
    @og_description = @location.description
    @og_image = @location.picture.url(:large)
    @og_lat = @location.lat
    @og_lng = @location.lng
  end

  def area
    @area = Area.find(params[:id])
    @locations = Location.joins(:area_locations).where('area_locations.area_id = ?', params[:id]).order(name: :asc)
    @tours = Tour.where('area_id =?', params[:id]).order(name: :asc)
    
    @og_type = "place:location"
    @og_url = "https://content.traipse.co/content/area/" + @area.id.to_s
    @og_title = @area.name
    @og_description = @area.intro_text
    @og_image = @area.intro_image.url(:large)
    @og_lat = @area.lat
    @og_lng = @area.lng
  end

  def tour
    @tour = Tour.includes({:tour_locations => :location}).order('tour_locations.order ASC').find(params[:id])
    
    @og_type = "place:location"
    @og_url = "https://content.traipse.co/content/tour/" + @tour.id.to_s
    @og_title = @tour.name
    @og_description = @tour.description
    @og_image = @tour.picture.url(:large)
    
    @start_loc = Location.find(@tour.start)
    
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

end
