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

  form do |f|
    f.inputs "Details" do
      f.input :name
      f.input :description
      f.input :duration
      f.input :locations, as: :check_boxes
    end
    f.submit
  end
end
