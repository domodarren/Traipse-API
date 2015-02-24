class CreateToursUsers < ActiveRecord::Migration
  def change
    create_table :tours_users do |t|
      t.references :tour, index: true
      t.references :user, index: true
    end
  end
end
