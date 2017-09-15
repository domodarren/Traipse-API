# This could be more RESTful

Rails.application.routes.draw do
  devise_for :user, :controllers => { :omniauth_callbacks => "api/v2/users" }

  scope '/administrator' do
    resources :users
  end

  namespace :api, defaults: {format: :json} do
    namespace :v1 do
    #scope "(v:api_version)" do

      # Pre-load all data
      get 'methods/blob'

      # Update user's data
      post 'methods/tours'
      post 'methods/locations'
      post 'methods/hints'
      post 'methods/answers'
      get 'methods/player_data'

      # ratings
      post 'methods/ratings'

      # Authentication
      post 'users/facebook_access_token'
      post 'users/google_id_token'
      post 'users/register'
      post 'users/change_password'
      post 'users/reset_password'
      post 'users/log_in'
      delete 'users/log_out'
    end
  
    namespace :v2 do
    #scope "(v:api_version)" do

      # Pre-load all data
      get 'methods/areas'
      get 'methods/blob'

      # Update user's data
      post 'methods/add_tours'
      post 'methods/add_locations'
      post 'methods/add_hints'
      post 'methods/answer'
      get 'methods/player_data'

      # ratings
      post 'methods/rate'

      # Authentication
      post 'users/facebook_access_token'
      post 'users/google_id_token'
      post 'users/register'
      post 'users/change_password'
      post 'users/reset_password'
      post 'users/log_in'
      delete 'users/log_out'
      
      #get 'users/facebook_access_token'
      #get 'users/google_id_token'
    end
    
    #legacy app adapter
    #get 'users/facebook_access_token' => 'api/v2/users/facebook_access_token'
    #post 'users/google_id_token' => 'api/v2/users/google_id_token'
    post 'users/facebook_access_token', to: 'v2/users#facebook_access_token'
    #get '*path', :to => redirect("/api/v2/%{path}")
  end

  get 'pages/index'
  root to: 'pages#index'
  get 'pages/privacy_policy'

  resources :areas do
    get 'leaderboard'

    collection do
      get 'search'
    end
  end

  get 'leaderboards' => 'users#leaderboards'

  resources :locations do
    collection do
      get 'search'
    end
  end

  resources :tours do
    collection do
      get 'search'
    end
  end

  resources :challenges do
    collection do
      get 'search'
    end
  end
  
  resources :users do
    collection do
      get 'search'
    end
  end

end
