class ApplicationController < ActionController::Base
  before_filter :authenticate_user_from_token!
  before_filter :authenticate_user!
 
  private
  
  def authenticate_admin!
    authenticate_or_request_with_http_basic("Admin") do |name, password|
      name == Rails.application.secrets.admin_user_name && password == Rails.application.secrets.admin_user_password
    end
  end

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

end