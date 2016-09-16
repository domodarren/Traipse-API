class Api::UsersController < ApplicationController
  skip_before_filter :authenticate_user!, only: [:register, :log_in, :reset_password, :facebook, :google_oauth2, :facebook_access_token, :google_id_token, :failure]

  def facebook_access_token
    if !params[:access_token].nil?
      #access-token auth
      
      # For extra security (recommended), you can provide an appsecret parameter,
      # tying your access tokens to your app secret.
      # (See https://developers.facebook.com/docs/reference/api/securing-graph-api/
      # You'll need to turn on 'Require proof on all calls' in the advanced section
      # of your app's settings when doing this.
      @graph = Koala::Facebook::API.new(params[:access_token])#, ENV['FACEBOOK_SECRET_KEY'])
      profile = @graph.get_object("me?fields=name,email")
      
      if profile['email'].nil?
        custom_error(['No user email retrieved from Facebook.','Response data: ' + profile])
      elsif profile['name'].nil?
        custom_error(['No user name retrieved from Facebook','Response data: ' + profile.to_json])
      elsif profile['id'].nil?
        custom_error(['No user Facebook ID retrieved from Facebook','Response data: ' + profile.to_json])
      else
        user = User.from_email(profile['name'], profile['email'], 'facebook', profile['id'])
        if user.valid?
          sign_in user
          send_auth(user.authentication_token)
        else
          custom_error(user.errors.full_messages)
        end
      end
      
    else #Web auth
      custom_error(['No FB access token found in input'])
    end
  end
  
  def google_id_token
    if !params[:id_token].nil?
      #id-token auth
      
      validator = GoogleIDToken::Validator.new
      jwt = validator.check(params[:id_token], ENV['GOOGLE_CONSUMER_KEY'], '706265412352-0q438sem4rfvjl097do99ma6d4au7c9b.apps.googleusercontent.com') #, required_audience, required_client_id)
      if jwt
        if jwt['email'].nil?
          custom_error('No email found for user via Google id_token')
        elsif jwt['name'].nil?
          custom_error('No name found for user via Google id_token, email: ' + jwt['email'])
        elsif jwt['id'].nil?
          custom_error('No name found for user via Google id_token, email: ' + jwt['email'])
        else
          user = User.from_email(jwt['name'], jwt['email'],'google_oauth2',jwt['id'])
          if user.valid?
            sign_in user
            send_auth(user.authentication_token)
          else
            custom_error(user.errors.full_messages)
          end
        end
      else
        custom_error("Cannot validate: #{validator.problem}")
      end

    else
      custom_error(['No Google id_token found in input'])
    end
  end
  
  def facebook
    if !params[:access_token].nil?
      #access-token auth
      
      # For extra security (recommended), you can provide an appsecret parameter,
      # tying your access tokens to your app secret.
      # (See https://developers.facebook.com/docs/reference/api/securing-graph-api/
      # You'll need to turn on 'Require proof on all calls' in the advanced section
      # of your app's settings when doing this.
      @graph = Koala::Facebook::API.new(params[:access_token])#, ENV['FACEBOOK_SECRET_KEY'])
      profile = @graph.get_object("me?fields=name,email")
      
      if profile['email'].nil?
        custom_error(['No user email retrieved from Facebook.','Response data: ' + profile])
      elsif profile['name'].nil?
        custom_error(['No user name retrieved from Facebook','Response data: ' + profile.to_json])
      elsif profile['id'].nil?
        custom_error(['No user Facebook ID retrieved from Facebook','Response data: ' + profile.to_json])
      else
        user = User.from_email(profile['name'], profile['email'], 'facebook', profile['id'])
        if user.valid?
          sign_in user
          send_auth(user.authentication_token)
        else
          custom_error(user.errors.full_messages)
        end
      end
      
      
    else #Web auth
      user = User.from_omniauth(request.env["omniauth.auth"])
    
      if user.valid?
        sign_in_and_redirect user
      else
        custom_error(user.errors.full_messages)
      end
    end
  end
  
  def google_oauth2
    if !params[:id_token].nil?
      #id-token auth
      
      validator = GoogleIDToken::Validator.new
      jwt = validator.check(params[:id_token], ENV['GOOGLE_CONSUMER_KEY'], ENV['GOOGLE_CONSUMER_KEY']) #, required_audience, required_client_id)
      if jwt
        if jwt['email'].nil?
          custom_error('No email found for user via Google id_token')
        elsif jwt['name'].nil?
          custom_error('No name found for user via Google id_token, email: ' + jwt['email'])
        elsif jwt['id'].nil?
          custom_error('No name found for user via Google id_token, email: ' + jwt['email'])
        else
          user = User.from_email(jwt['name'], jwt['email'],'google_oauth2',jwt['id'])
          if user.valid?
            sign_in user
            send_auth(user.authentication_token)
          else
            custom_error(user.errors.full_messages)
          end
        end
      else
        custom_error("Cannot validate: #{validator.problem}")
      end

    else
      #Web auth
      user = User.from_omniauth(request.env["omniauth.auth"])
    
      if user.valid?
        sign_in_and_redirect user
      else
        custom_error(user.errors.full_messages)
      end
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