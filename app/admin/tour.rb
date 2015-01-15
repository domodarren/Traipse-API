ActiveAdmin.register Tour do
  config.filters = false

  controller do
    def permitted_params
      params.permit!
    end
  end
end
