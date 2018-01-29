class AddAudioAndYoutubeFieldsToHints < ActiveRecord::Migration[5.1]
  def change
    add_attachment :hints, :audio
    add_column :hints, :youtube, :string, null: true
  end
end
