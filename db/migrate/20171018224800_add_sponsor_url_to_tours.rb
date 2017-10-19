class AddSponsorUrlToTours < ActiveRecord::Migration[5.1]
    def change
        add_column :tours, :sponsor_url, :string
    end
end
