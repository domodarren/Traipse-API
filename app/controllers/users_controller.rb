class UsersController < ApplicationController
  helper_method :sort_column, :sort_direction, :the_query
  
  before_action :set_user, only: [:show, :update, :update_user, :destroy]
  before_action :set_admin_role, except: [:leaderboards]

  skip_before_action :authenticate_user!, only: [:leaderboards]

  def sort_column
    User.column_names.include?(params[:sort]) ? params[:sort] : "name"
  end
  
  def sort_direction
    %w[asc desc].include?(params[:direction]) ? params[:direction] : "asc"
  end
  
  def the_query
    params[:search].blank? ? nil : params[:search]
  end

  def leaderboards
    @users = User.order(total_points: :desc).limit(50)
  end

  def index
    @users = User.all.select('users.*, count(answers.correct) AS num_challenges, string_agg(area_admins.area_id::text, \', \') AS areas_administrated, string_agg(areas.name, \'; \') AS areas_administrated_names')
      .left_joins(:answers)
      .joins('LEFT OUTER JOIN area_admins ON users.id=area_admins.user_id')
      .joins('LEFT OUTER JOIN areas ON areas.id=area_admins.area_id')
      .group('users.id')
      .order(sort_column + " " + sort_direction)
      .paginate(:page => params[:page], :per_page => 50)
  end

  def set_admin_role
    if !current_user.admin && !current_user.traipse_admin
      redirect_to root_path
    end
  end

  def show
  end
  
  def search
    #CREATE INDEX user_txt_idx ON users USING GIN (to_tsvector('english', (email || ' ' || name)));
    #SELECT * FROM users
    #WHERE to_tsvector('english', (email || ' ' || name)) @@ plainto_tsquery('english','carmel');

    if (!the_query.nil?)
      #users = User.all.where('to_tsvector(\'english\', (email || \' \' || name)) @@ plainto_tsquery(\'english\',?)', params[:search]).paginate(:page => params[:page], :per_page => 50);
      @users = User.all.select('users.*, count(answers.correct) AS num_challenges, string_agg(area_admins.area_id::text, \', \') AS areas_administrated, string_agg(areas.name, \'; \') AS areas_administrated_names')
      .left_joins(:answers)
      .joins('LEFT OUTER JOIN area_admins ON users.id=area_admins.user_id')
      .joins('LEFT OUTER JOIN areas ON areas.id=area_admins.area_id')
      .where('users.email ILIKE ? OR users.name ILIKE ?', "%#{the_query}%", "%#{the_query}%")
      .group('users.id')
      .order(sort_column + " " + sort_direction)
      .paginate(:page => params[:page], :per_page => 50);
    
    else 
      @users = User.all.select('users.*, count(answers.correct) AS num_challenges, string_agg(area_admins.area_id::text, \', \') AS areas_administrated, string_agg(areas.name, \'; \') AS areas_administrated_names')
      .left_joins(:answers)
      .joins('LEFT OUTER JOIN area_admins ON users.id=area_admins.user_id')
      .joins('LEFT OUTER JOIN areas ON areas.id=area_admins.area_id')
      .group('users.id')
      .order(sort_column + " " + sort_direction)
      .paginate(:page => params[:page], :per_page => 50);
    end

    render template: 'users/index'
  end

  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params)

    respond_to do |format|
      if @user.save
        format.html { redirect_to users_path, notice: 'User was successfully created.' }
        format.json { render :show, status: :created, user: @user }
      else
        format.html { render :new }
        format.json { render json: @user.errors, status: :unprocessable_entity }
      end
    end
  end

  def edit
    @user = User.select('users.*, count(DISTINCT locations.id) AS num_user_locations, count(DISTINCT tours.id) AS num_user_tours, count(DISTINCT location_challenges.location_id) AS num_locs_attempted, count(DISTINCT location_challenges_correct.location_id) AS num_locs_correct, count(DISTINCT tour_challenges.tour_id) AS num_tours_attempted, count(DISTINCT tour_challenges_correct.tour_id) AS num_tours_correct')
      .joins('LEFT OUTER JOIN locations ON locations.user_id=users.id')
      .joins('LEFT OUTER JOIN tours ON tours.user_id=users.id')
      .joins('LEFT OUTER JOIN answers ON answers.user_id=users.id')
      .joins('LEFT OUTER JOIN answers AS correct_answers ON correct_answers.user_id=users.id AND answers.correct=true')
      .joins('LEFT OUTER JOIN location_challenges ON location_challenges.challenge_id=answers.challenge_id')
      .joins('LEFT OUTER JOIN location_challenges AS location_challenges_correct ON location_challenges_correct.challenge_id=correct_answers.challenge_id')
      .joins('LEFT OUTER JOIN tour_challenges ON tour_challenges.challenge_id=answers.challenge_id')
      .joins('LEFT OUTER JOIN tour_challenges AS tour_challenges_correct ON tour_challenges_correct.challenge_id=correct_answers.challenge_id')
      .group('users.id')
      .find(params[:id])
    @user_areas = UserArea.includes(:area).where('user_areas.user_id=?',params[:id])
    @answers = Answer.select('answers.*, string_agg(DISTINCT locations.id::text, \', \') AS location_id, string_agg(DISTINCT locations.name, \', \') AS location_name, string_agg(DISTINCT tours.id::text, \', \') AS tour_id, string_agg(DISTINCT tours.name, \', \') AS tour_name')
      .joins('JOIN challenges on answers.challenge_id=challenges.id')
      .joins('LEFT OUTER JOIN location_challenges on location_challenges.challenge_id=challenges.id')
      .joins('LEFT OUTER JOIN locations on location_challenges.location_id=locations.id')
      .joins('LEFT OUTER JOIN tour_challenges on tour_challenges.challenge_id=challenges.id')
      .joins('LEFT OUTER JOIN tours on tour_challenges.tour_id=tours.id')
      .where('answers.user_id=?',params[:id])
      .group('answers.id')
      .order('answers.updated_at DESC')
      .limit(100)
  end

  def update
    respond_to do |format|
      if @user.update_attributes(user_params)
        format.html { redirect_to users_path, notice: 'User was successfully updated.' }
        format.json { render :show, status: :created, user: @user }
      else
        format.html { render :edit }
        format.json { render json: @user.errors, status: :unprocessable_entity }
      end
    end
  end

  def update_user
    respond_to do |format|
      if @user.update_attributes(user_params)
        format.html { redirect_to users_path, notice: 'User was successfully updated.' }
        format.json { render :show, status: :created, user: @user }
      else
        format.html { render :edit }
        format.json { render json: @user.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @user.destroy
    respond_to do |format|
      format.html { redirect_to users_path, notice: 'User was successfully destroyed.' }
      format.json { head :no_content }
    end
  end

  private

    def set_user
      @user = User.find(params[:id])
    end

    def user_params
      if current_user.traipse_admin
        params.require(:user).permit(:admin, :traipse_admin, :name, :email, :password, :password_confirmation, area_admins_attributes: [:area_id, :user_id, :_destroy, :id])
      else
        params.require(:user).permit(:name, :email, :password, :password_confirmation)
      end
    end
end
