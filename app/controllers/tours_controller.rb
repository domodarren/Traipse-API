class ToursController < ApplicationController
  before_action :set_tour, only: [:show, :edit, :update, :destroy]
  before_action :require_admin, only: [:index, :show, :edit, :update, :destroy]
  
  helper_method :sort_column, :sort_direction, :the_query

  def sort_column
    Tour.column_names.include?(params[:sort]) ? params[:sort] : "name"
  end
  
  def sort_direction
    %w[asc desc].include?(params[:direction]) ? params[:direction] : "asc"
  end
  
  def the_query
    params[:search].blank? ? nil : params[:search]
  end
  
  
  def index
    @tours = Tour.includes({:tour_locations => :location}).all.order(sort_column + " " + sort_direction).paginate(:page => params[:page], :per_page => 50);
  end

  def show
    @tour = Tour.includes({:tour_locations => :location}).order('tour_locations.order ASC').find(params[:id])
  end

  def new
    @tour = Tour.new
    #@tour.tour_locations.build
    @tour.tour_challenge = TourChallenge.new
  end

  def edit
    @tour = Tour.includes({:tour_locations => :location}).order('tour_locations.order ASC').find(params[:id])
  end

  def search
    #CREATE INDEX tour_txt_idx ON tours USING GIN (to_tsvector('english', (name || ' ' || description || ' ' || sponsor_text)));
    #SELECT * FROM tours
    #WHERE to_tsvector('english', (name || ' ' || description || ' ' || sponsor_text)) @@ plainto_tsquery('english','families downtown');


    if (!the_query.nil?)
      @tours = Tour.all.where('to_tsvector(\'english\', (COALESCE(tours.name, \'\') || \' \' || COALESCE(tours.description, \'\') || \' \' || COALESCE(tours.sponsor_text, \'\'))) @@ plainto_tsquery(\'english\',?)', params[:search]).order(sort_column + " " + sort_direction).paginate(:page => params[:page], :per_page => 50);
    else 
      @tours = Tour.all.paginate(:page => params[:page]);
    end

    render template: 'tours/index'
  end

  def create
    @tour = Tour.new(tour_params)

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
  end

  def destroy
    @tour.destroy
    respond_to do |format|
      format.html { redirect_to tours_url, notice: 'Tour was successfully destroyed.' }
      format.json { head :no_content }
    end
  end

  private
    def set_tour
      @tour = Tour.find(params[:id])
    end

    def tour_params
      params.require(:tour).permit!
    end
end
