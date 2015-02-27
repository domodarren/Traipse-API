ActiveAdmin.register User do
  menu priority: 4

  filter :tours
  filter :email

  actions :all, :except => [:new, :edit]

  index do
    column :email
    column "Challenges Completed" do |u|
      u.challenges_completed
    end
    actions
  end

  show do |user|
    attributes_table do
      row :email
      row :last_sign_in_at
      row :duration
    end
  end
end
