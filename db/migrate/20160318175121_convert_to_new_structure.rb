class ConvertToNewStructure < ActiveRecord::Migration
  def change

    change_table :users do |t|
      t.boolean :traipse_admin, default: false
      t.boolean :admin, default: false
    end

    change_table :tours do |t|
      t.references :location, index: true
      t.references :area
    end

    change_table :locations do |t|
      t.references :area
      t.integer :user_id
      t.boolean :approved, default: false
    end

    Location.all.each do |location|
      location.approved = true
      location.save

      TourLocation.create(tour_id: location.tour_id, location_id: location.id)
    end
  end
end
