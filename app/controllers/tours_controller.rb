class ToursController < ApplicationController
  before_action :set_tour, only: [:show, :edit, :update, :destroy]
  before_action :require_admin, only: [:index, :show, :edit, :update, :destroy]
  
  def index
    @tours = Tour.all
  end

  def show
    @tour = Tour.joins({:tour_locations => :location}).find(params[:id])
  end

  def new
    @tour = Tour.build
    @tour.tour_locations.build
  end

  def edit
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
