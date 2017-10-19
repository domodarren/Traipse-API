class CreateAreaAdmins < ActiveRecord::Migration[5.1]
  def change
    create_table :area_admins do |t|
      t.references :user, index: true
      t.references :area, index: true
    end
  end
end
