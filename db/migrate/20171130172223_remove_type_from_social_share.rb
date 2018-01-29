class RemoveTypeFromSocialShare < ActiveRecord::Migration[5.1]
  def change
    remove_column :social_shares, :type, :string
    add_column :social_shares, :share_type, :string
  end
end
