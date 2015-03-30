ActiveAdmin.register Challenge do
  menu priority: 3

  filter :location

  controller do
    def permitted_params
      params.permit!
    end

    def scoped_collection
      Challenge.joins(:location)
    end
  end

  index do
    column :location
    column "Tour" do |c|
      c.location && c.location.tour && c.location.tour.name
    end
    actions
  end

  show do |tour|
    attributes_table do
      row "Tour" do |c|
        c.location && c.location.tour && c.location.tour.name
      end
      row :location
      row :question
      row :solutions_text
    end
  end

  form do |f|

    f.inputs "Details" do
      f.input :location
      f.input :question
      f.input :difficulty
      f.input :solutions_text, label: 'Solutions in lowercase (format: bob,sue,ann)'
      f.input :success_text, as: :string
    end

    f.inputs "Hints" do
      li class: 'string input optional stringish' do
        "Each challenge must have 1 regular hint and 1 bonus hint"
      end
      f.has_many :hints, header: '' do |hf|
        hf.input :challenge_id, as: :hidden
        hf.input :body, as: :string, label: 'Hint'
        hf.input :bonus, label: 'Is a bonus hint'
      end
    end

    div do
      f.object.errors.full_messages
    end

    f.submit
  end
end
