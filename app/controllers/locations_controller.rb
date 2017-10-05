class LocationsController < ApplicationController
  helper_method :sort_column, :sort_direction, :the_query
  before_action :set_location, only: [:show, :edit, :update, :destroy]
  before_action :require_admin_locations, only: [:show, :edit, :update, :destroy]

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
    @location = Location.includes(:location_challenges, :challenges, :availabilities).find(params[:id])
  end

  def new
    @location = Location.new
  end

  def edit
  end

  def create
    @location = Location.new(location_params)
    @location.user_id = current_user.id

    if current_user.admin
      @location.approved = true
    end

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
    respond_to do |format|
      if @location.update(location_params)
        format.html { redirect_to @location, notice: 'Location was successfully updated.' }
        format.json { render :show, status: :ok, location: @location }
      else
        format.html { render :edit }
        format.json { render json: @location.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @location.destroy
    respond_to do |format|
      format.html { redirect_to locations_url, notice: 'Location was successfully destroyed.' }
      format.json { head :no_content }
    end
  end

  private
    def set_location
      @location = Location.includes(:location_challenges, :challenges, :availabilities).find(params[:id])
    end

    def location_params
      params.require(:location).permit!
    end

    def require_admin_locations
      if !current_user.admin || !current_user.traipse_admin
        redirect_to locations_path
      end
    end
end
