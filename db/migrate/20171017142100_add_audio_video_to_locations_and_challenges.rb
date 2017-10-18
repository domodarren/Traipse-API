class AddAudioVideoToLocationsAndChallenges < ActiveRecord::Migration[5.1]
    def change
        add_attachment :locations, :audio
        add_column :locations, :vimeo, :string, null: true
        
        add_attachment :challenges, :audio
        add_column :challenges, :vimeo, :string, null: true
    end
end
