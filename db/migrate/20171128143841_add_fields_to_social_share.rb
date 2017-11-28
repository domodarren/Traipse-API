class AddFieldsToSocialShare < ActiveRecord::Migration[5.1]
  def change
    add_reference :social_shares, :custom_traipse, foreign_key: true, required: false
    add_column :social_shares, :type, :string, required: true, default: 'facebook'
  end
end
