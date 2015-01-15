ActiveAdmin.register Tour do
  config.filters = false

  controller do
    def permitted_params
      params.permit!
    end
  end

  index do
    column :name
    column :duration
    actions
  end

  show do |tour|
    attributes_table do
      row :name
      row :description
      row :duration
    end
  end
end
