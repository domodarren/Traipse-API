# This could be more RESTful

Rails.application.routes.draw do
  devise_for :user, :controllers => { :omniauth_callbacks => "api/v2/users", :registrations => "registrations" }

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
      post 'users/change_name'
      
      post 'users/change_email'
      post 'users/reset_password'
      post 'users/reset_password.json', to: 'users#reset_password'
      post 'users/log_in'
      delete 'users/log_out'
    end
  
    namespace :v2 do
    #scope "(v:api_version)" do

      get 'methods/areas'
      get 'methods/blob'   
      get 'methods/admin_areas'
      get 'methods/admin_blob'
      get 'methods/player_data'
      
      post 'methods/add_tours'
      post 'methods/add_locations'
      post 'methods/add_hints'
      post 'methods/answer'
      post 'methods/social'
      get 'methods/social'
      post 'methods/register_device'
      get 'methods/notification'

      # ratings
      post 'methods/rate'

      # Authentication
      post 'users/facebook_access_token'
      post 'users/google_id_token'
      post 'users/register'
      post 'users/change_password'
      get 'users/change_password'
      post 'users/change_name'
      post 'users/change_email'
      post 'users/reset_password'
      post 'users/log_in'
      delete 'users/log_out'
      
      #custom_traipse
      post 'methods/custom_traipse', to: 'methods#custom_traipse'
      get 'methods/custom_traipse', to: 'methods#custom_traipse'
      delete 'methods/custom_traipse', to: 'methods#delete_custom_traipse'
      post 'methods/share_custom_traipse', to: 'methods#share_custom_traipse'
      get 'methods/share_custom_traipse', to: 'methods#share_custom_traipse'
    end
    
    #legacy app adapter
    post 'users/facebook_access_token', to: 'v2/users#facebook_access_token'
    post 'users/google_id_token', to: 'v2/users#google_id_token'
  end

  get 'pages/index' => 'content#index'
  root to: 'content#index'
  
  # get 'pages/privacy_policy'
  # get 'pages/t_and_c'

  get 'leaderboards' => 'users#leaderboards'
  
  get 'content/location/:id' => 'content#location'
  get 'content/tour/:id' => 'content#tour'
  get 'content/area/:id' => 'content#area'
  get 'content/custom_traipse/:id' => 'content#custom_traipse'
  get 'content/leaderboard' => 'content#leaderboard'
  get 'content/leaderboard/:area_id' => 'content#leaderboard'

  resources :areas do
    get 'leaderboard'
    collection do
      get 'search'
    end
    member do
      get 'report'
    end
  end

  resources :locations do
    collection do
      get 'search'
    end
    member do
      get 'report'
    end
  end

  resources :tours do
    collection do
      get 'search'
    end
    member do
      get 'report'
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

  resources :categories do
    collection do
      get 'search'
    end
  end

end
