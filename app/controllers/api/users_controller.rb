class Api::UsersController < ApplicationController
  skip_before_filter :authenticate_user!, only: [:sign_up_user, :sign_in_user]

  def sign_up_user
    user = User.create(email: params[:email], password: params[:password], password_confirmation: params[:password])
    if user.valid?
      sign_in user
      render json: {user_token: user.authentication_token}
    else
      unauthorized
    end
  end

  def sign_in_user
    user = User.where(email: params[:email]).first
    if user && user.valid_password?(params[:password])
      sign_in user
      render json: {user_token: user.authentication_token}
    else
      unauthorized
    end
  end

  def sign_out_user
    if current_user
      sign_out current_user
      render json: {success: true}
    else
      unauthorized
    end
  end
end