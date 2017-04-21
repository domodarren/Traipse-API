class AddSponsorTextColorToTours < ActiveRecord::Migration
  def self.up
    add_column :tours, :sponsor_text_color, :string
  end

  def self.down
    remove_column :tours, :sponsor_text_color
  end
end
