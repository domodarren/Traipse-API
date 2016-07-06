class CreateLocationsUsers < ActiveRecord::Migration
  def change
    create_table :locations_users do |t|
      t.references :location, index: true
      t.references :user, index: true
    end
  end
end
