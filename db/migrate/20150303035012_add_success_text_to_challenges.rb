class AddSuccessTextToChallenges < ActiveRecord::Migration
  def change
    add_column :challenges, :success_text, :text
  end
end
