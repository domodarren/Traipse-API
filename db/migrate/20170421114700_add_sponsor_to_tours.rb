class AddSponsorToTours < ActiveRecord::Migration
  def self.up
    add_attachment :tours, :sponsor_splash_picture
    add_attachment :tours, :sponsor_picture
    add_column :tours, :sponsor_text, :string
    add_column :tours, :sponsor_bg_color, :string
  end

  def self.down
    remove_attachment :tours, :sponsor_splash_picture
    remove_attachment :tours, :sponsor_picture
    remove_column :tours, :sponsor_text
    remove_column :tours, :sponsor_bg_color
  end
end
