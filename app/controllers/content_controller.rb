class ContentController < ApplicationController
  skip_before_action :authenticate_user!

  def location
    @location = Location.includes(:location_challenges, :challenges, :availabilities).find(params[:id])
  end

  def area
    @area = Area.find(params[:id])
    @locations = Location.joins(:area_locations).where('area_locations.area_id = ?', params[:id]).order(name: :asc)
    @tours = Tour.where('area_id =?', params[:id]).order(name: :asc)
  end

  def tour
    @tour = Tour.includes({:tour_locations => :location}).order('tour_locations.order ASC').find(params[:id])
  end
  #
  #def index
  #  @users = User.order(sort_column + " " + sort_direction).paginate(:page => params[:page], :per_page => 50)
  #end
  #
  #def show
  #end

end
