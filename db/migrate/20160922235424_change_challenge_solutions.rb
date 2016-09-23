class ChangeChallengeSolutions < ActiveRecord::Migration
  def change
    change_column :challenges, :solutions, :string, :array => true, :default => '{}'
  end
end
