class ChallengesController < ApplicationController
  before_action :set_challenge, only: [:show, :edit, :update, :destroy]
  before_action :require_admin, only: [:index, :show, :edit, :update, :destroy]
  
  def index
    @challenges = Challenge.left_joins(challenge_categories: :category).select('challenges.*, array_to_string(array_agg(categories.name), \',<br />\') AS categories_txt').group('challenges.id').paginate(:page => params[:page], :per_page => 50)
  end

  #def search
  #  
  #  
  #  conditions = []
  #
  #  if params[:search].present?
  #    conditions << { query_string: {
  #      default_field: '_all', query: params[:search].downcase }
  #    }
  #  end
  #
  #  @challenges = Challenge.search(
  #    query: { bool: { must: conditions } }
  #  ).records
  #
  #  render template: 'challenges/index'
  #end

  def search
    #CREATE INDEX challenge_txt_idx ON challenges USING GIN (to_tsvector('english', (question || ' ' || success_text)));
    #SELECT * FROM challenges
    #WHERE to_tsvector('english', (question || ' ' || success_text)) @@ plainto_tsquery('city baltimore');

    if (!params[:search].blank?)
      @challenges = Challenge.left_joins(challenge_categories: :category).select('challenges.*, array_to_string(array_agg(categories.name), \',<br />\') AS categories_txt').where('to_tsvector(\'english\', (question || \' \' || success_text)) @@ plainto_tsquery(\'english\',?)', params[:search]).group('challenges.id').paginate(:page => params[:page], :per_page => 50)
    else 
      @challenges = Challenge.left_joins(challenge_categories: :category).select('challenges.*, array_to_string(array_agg(categories.name), \',<br />\') AS categories_txt').group('challenges.id').paginate(:page => params[:page], :per_page => 50)
    end

    render template: 'challenges/index'
  end

  def show
    @challenge = Challenge.left_joins(challenge_categories: :category).select('challenges.*, array_to_string(array_agg(categories.name), \', \') AS categories_txt').group('challenges.id').find(params[:id])
  end

  def new
    @challenge = Challenge.new
  end

  def edit
    @challenge = Challenge.includes({challenge_categories: :category}).find(params[:id])
  end

  def create
    @challenge = Challenge.new(challenge_params)

    respond_to do |format|
      if @challenge.save
        format.html { redirect_to @challenge, notice: 'Challenge was successfully created.' }
        format.json { render :show, status: :created, challenge: @challenge }
      else
        format.html { render :new }
        format.json { render json: @challenge.errors, status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if @challenge.update(challenge_params)
        format.html { redirect_to @challenge, notice: 'Challenge was successfully updated.' }
        format.json { render :show, status: :ok, challenge: @challenge }
      else
        format.html { render :edit }
        format.json { render json: @challenge.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @challenge.destroy
    respond_to do |format|
      format.html { redirect_to challenges_url, notice: 'Challenge was successfully destroyed.' }
      format.json { head :no_content }
    end
  end

  private
    def set_challenge
      @challenge = Challenge.find(params[:id])
    end

    def challenge_params
      params.require(:challenge).permit(:tour_id, :location_id, :question, :solutions, :success_text, :difficulty, :disabled, :challenge_type, :interior, :vimeo, :image, :audio,
      hints_attributes: [ :id, :challenge_id, :order, :body, :bonus, :image, :_destroy],
      solution_attributes: [ :id, :challenge_id, :order, :text, :correct, :image, :_destroy],
      challenge_categories_attributes: [ :id, :category_id, :challenge_id, :_destroy])
    end
end
