class ApplicationController < ActionController::Base
  before_action :authenticate_user_from_token!
  before_action :authenticate_user!
 
  private


  def authenticate_user_from_token!
    user_email = params[:email].presence
    user = user_email && User.find_by_email(user_email)

    if user && Devise.secure_compare(user.authentication_token, params[:user_token])
      sign_in user, store: false
    end
  end

  private

  def ok
    render json: {success: true}, status: :ok
  end

  def failed_transaction
    render json: {success: false}
  end

  def custom_error(error_messages)
    render json: {success: false, errors: error_messages}
  end

  def unauthorized
    render nothing: true, status: 401
  end
  
  def require_admin
    if !current_user.traipse_admin
      redirect_to root_path
    end
  end
  
  def require_admin_or_area_admin
    if !(current_user.traipse_admin || current_user.administrated_areas.exists?(@area.id))
      redirect_to root_path
    end
  end

end