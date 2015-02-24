class Api::UsersController < ApplicationController
  skip_before_filter :authenticate_user!, only: [:sign_up_user, :sign_in_user]

  def register
    user = User.create(name: params[:name], email: params[:email], password: params[:password], password_confirmation: params[:password])
    if user.valid?
      sign_in user
      send_auth(user.authentication_token)
    else
      custom_error(user.errors.full_messages)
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

  def log_in
    user = User.where(email: params[:email]).first
    if user && user.valid_password?(params[:password])
      sign_in user
      send_auth(user.authentication_token)
    else
      unauthorized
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

  ded send_auth(token)
    render json: {user_token: token}
  end
end