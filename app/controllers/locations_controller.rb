class LocationsController < ApplicationController
  before_action :set_location, only: [:show, :edit, :update, :destroy]
  before_action :set_user_role, only: [:show, :edit, :update, :destroy]


  def index
    @locations = Location.all
    @user_locations = Location.where(:user_id => current_user.id).load
  end

  def search
    if params[:search].present?
      @locations = Location.search(params[:search])
    else
      @locations = Location.all
    end
  end

  def set_user_role
    if !current_user.admin
      redirect_to locations_path
    end
    else
  end

  def show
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
      @location = Location.find(params[:id])
    end

    def location_params
      params.require(:location).permit(:lat, :lng, :address, :approved, :name, :description, :notes, :difficulty, :tour_id, :start, :position, :twitter, :completed_picture,
      challenges_attributes: [ :id, :tour_id, :location_id, :question, :solutions, :success_text, :difficulty, :_destroy])
    end
end
