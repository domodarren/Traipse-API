class AddDisabledToChallenges < ActiveRecord::Migration[4.1]
  def self.up
    add_column :challenges, :disabled, :boolean, null: false, default: false
    add_index :challenges, :disabled
  end

  def self.down
    remove_column :challenges, :disabled
  end
end
