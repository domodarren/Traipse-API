class AddIntroFieldsToAreas < ActiveRecord::Migration[5.1]
  def self.up
    add_attachment :areas, :intro_image
    add_column :areas, :url, :string, null: true
    add_column :areas, :intro_text, :text, null: true
  end

  def self.down
    remove_attachment :areas, :intro_image
    remove_column :areas, :url
    remove_colum :areas, :intro_text
  end
end
