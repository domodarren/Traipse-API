# This could be more RESTful

Rails.application.routes.draw do
  devise_for :user, :controllers => { :omniauth_callbacks => "api/users" }

  get '/user/:id/edit', to: 'users#edit', as: 'edit_user'
  put '/user/:id', to: 'users#update_user', as: 'update_user'

  scope '/administrator' do
    resources :users
  end

  namespace :api, defaults: {format: :json} do
    scope "(v:api_version)" do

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
      post 'users/register'
      post 'users/change_password'
      post 'users/reset_password'
      post 'users/log_in'
      delete 'users/log_out'
    end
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

end
