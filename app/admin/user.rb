ActiveAdmin.register User do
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

end
