class UsersController < ApplicationController
  helper_method :sort_column, :sort_direction, :the_query
  
  before_action :set_user, only: [:show, :edit, :update, :update_user, :destroy]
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
    @users = User.select('users.*', 'count(answers.correct) as num_challenges').joins(:answers).group('users.id').order(sort_column + " " + sort_direction).paginate(:page => params[:page], :per_page => 50)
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
      @users = User.all.where('email ILIKE ? OR name ILIKE ?', "%#{the_query}%", "%#{the_query}%").order(sort_column + " " + sort_direction).paginate(:page => params[:page], :per_page => 50);
    
    else 
      @users = User.all.paginate(:page => params[:page]);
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
