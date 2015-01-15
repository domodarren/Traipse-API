ActiveAdmin.register Location do
  filter :tour

  controller do
    def permitted_params
      params.permit!
    end
  end

  index do
    column :name
    column :address
    actions
  end

  show do |location|
    attributes_table do
      row :name
      row :description
      row :address
      row :created_at
      row :updated_at
    end
  end

  form do |f|
    f.inputs "Details" do
      f.input :name
      f.input :description
      f.input :picture, as: :file, hint: image_tag(f.object.picture.url(:medium))
    end
    f.inputs "Location" do
      f.input :address, label: "Street Address"
      f.input :lat, label: "Latitude"
      f.input :long, label: "Longitude"
    end
    f.inputs "Admin" do
      f.input :notes
    end
    f.submit
  end
end
