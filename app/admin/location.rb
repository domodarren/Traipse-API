ActiveAdmin.register Location do
  menu priority: 2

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
      row :tour
      row :name
      row :description
      row :address
      row :created_at
      row :updated_at
    end
  end

  form do |f|
    f.inputs "Details" do
      f.input :tour
      f.input :name
      f.input :description
      f.input :difficulty, label: "Difficulty (1-5)"
      f.input :picture, as: :file, hint: (image_tag(f.object.picture.url(:medium)) if f.object.picture.present?)
      f.input :start, as: :boolean
      f.input :position
      f.input :twitter, label: "Twitter handle, ex: @TraipseApp"
    end

    f.inputs "Location" do
      f.input :address, label: "Street Address"
      f.input :lat, label: "Latitude"
      f.input :lng, label: "Longitude"
    end

    # f.inputs "Challenges" do
    #   f.has_many :challenges do |cf|
    #     cf.input :question
    #     cf.input :solutions
    #     cf.has_many :hints, header: 'HINTS' do |hf|
    #       hf.input :body
    #       hf.input :bonus
    #     end
    #   end
    # end

    f.inputs "Admin" do
      f.input :notes
    end

    f.submit
  end
end
