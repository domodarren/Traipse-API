class CreateSocialShares < ActiveRecord::Migration[5.1]
  def change
    create_table :social_shares do |t|
      t.references :area, foreign_key: true, required: true
      t.references :location, foreign_key: true, required: false
      t.references :user, foreign_key: true, required: true
      t.references :tour, foreign_key: true, required: false
      t.integer :reward_points, defailt: 0

      t.timestamps
    end
  end
end
