class Api::UsersController < ApplicationController
  skip_before_filter :authenticate_user!, only: [:register, :log_in, :reset_password, :facebook, :google_oauth2, :failure]

  def facebook 
    user = User.from_omniauth(request.env["omniauth.auth"])
    
    #if user.persisted?
      #sign_in user
      #send_auth(user.authentication_token)
    #else
    #  session["devise.facebook_data"] = request.env["omniauth.auth"]
    #  redirect_to new_user_registration_url
    #end
    if user.valid?
      sign_in user
      send_auth(user.authentication_token)
    else
      custom_error(user.errors.full_messages)
    end
  end
  
  def google_oauth2
    user = User.from_omniauth(request.env["omniauth.auth"])
    
    #if user.persisted?
      #sign_in user
      #send_auth(user.authentication_token)
    #else
    #  session["devise.facebook_data"] = request.env["omniauth.auth"]
    #  redirect_to new_user_registration_url
    #end
    if user.valid?
      sign_in user
      send_auth(user.authentication_token)
    else
      custom_error(user.errors.full_messages)
    end
  end
  
  def register
    user = User.create(name: params[:name], email: params[:email], password: params[:password], password_confirmation: params[:password])
    if user.valid?
      sign_in user
      send_auth(user.authentication_token)
    else
      custom_error(user.errors.full_messages)
    end
  end

  def log_in
    user = User.where(email: params[:email]).first
    if user && user.valid_password?(params[:password])
      sign_in user
      send_auth(user.authentication_token)
    else
      unauthorized
    end
  end

  def change_password
    if current_user?
      curent_user.password = params[:password]
      curent_user.confirm_password = params[:password] 
      if current_user.save
        ok
      else
        failed_transaction
      end
    else
      unauthorized
    end
  end

  def reset_password
    user = User.find_by(email: params[:email])

    if user
      user.send_reset_password_instructions
      respond_to do |format|
        format.json { render json: { msg: "Password reset sent to #{user.email}" } }
      end
    else
      respond_to do |format|
        format.json { render json: { msg: "#{params[:email]} not found." } }
      end
    end
  end

  def log_out
    if current_user
      sign_out current_user
      ok
    else
      unauthorized
    end
  end

  private

  def send_auth(token)
    render json: {user_token: token}
  end
end