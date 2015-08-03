ActiveAdmin.register Tour do
  menu priority: 1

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
      f.input :duration, label: "Duration (hours)"
      f.input :picture, as: :file, hint: (image_tag(f.object.picture.url(:medium)) if f.object.picture.present?)
    end

    f.inputs "Bonus Challenge", for: [:challenge, f.object.challenge || Challenge.new] do |bonus_form|
      bonus_form.input :question
      bonus_form.input :solutions_text, label: 'Solutions in lowercase (format: bob,sue,ann)'
      bonus_form.input :success_text, as: :string
    end

    f.input :active, as: :boolean
    
    f.submit
  end
end
