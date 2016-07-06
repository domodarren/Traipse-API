class AddCompletedPictureToLocations < ActiveRecord::Migration
  def self.up
    add_attachment :locations, :completed_picture
  end

  def self.down
    remove_attachment :locations, :completed_picture
  end
end
