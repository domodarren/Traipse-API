Rails.application.routes.draw do
  ActiveAdmin.routes(self)
  devise_for :user

  namespace :api, defaults: {format: :json} do
    scope "(v:api_version)" do
      get 'global/blob'
      post 'users/sign_up_user'
      post 'users/sign_in_user'
      delete 'users/sign_out_user'
    end
  end

  get 'pages/index'
  root to: 'pages#index'
end
