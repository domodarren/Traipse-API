class CreateUserTours < ActiveRecord::Migration
  def change
    create_table :user_tours do |t|
      t.references :user, index: true
      t.references :tour, index: true

      t.timestamps
    end
  end
end
