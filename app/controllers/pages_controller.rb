class PagesController < ApplicationController
  skip_before_action :authenticate_user!
  before_action :check_admin_rights, only: [:index]

  def index
    if current_user
      if @admin_rights
        redirect_to '/areas'
      end
    else
      
    end
  end

  def privacy_policy
  end
  
  private
    def check_admin_rights 
      if current_user
        if current_user.traipse_admin
          @admin_rights = "traipse_admin"
        elsif current_user.administrated_areas.count > 0
          @admin_rights = "area_admin"
        else
          @admin_rights = false
        end
      else
        @admin_rights = false
      end
    end
end
