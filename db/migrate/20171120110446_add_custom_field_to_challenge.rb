class AddCustomFieldToChallenge < ActiveRecord::Migration[5.1]
  def change
    add_column :challenges, :custom, :boolean, default: false
    add_index :challenges, :custom
  end
end
