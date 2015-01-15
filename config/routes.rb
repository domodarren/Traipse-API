Rails.application.routes.draw do
  ActiveAdmin.routes(self)

  namespace :api, defaults: {format: :json} do
    scope "(v:api_version)" do
      
    end
  end

  get 'pages/index'
  root to: 'pages#index'

end
