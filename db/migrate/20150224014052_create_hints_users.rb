class CreateHintsUsers < ActiveRecord::Migration
  def change
    create_table :hints_users do |t|
      t.references :hint, index: true
      t.references :user, index: true
    end
  end
end
