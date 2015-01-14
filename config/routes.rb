Rails.application.routes.draw do
  namespace :api, defaults: {format: :json} do
    scope "(v:api_version)" do
      
    end
  end
end
