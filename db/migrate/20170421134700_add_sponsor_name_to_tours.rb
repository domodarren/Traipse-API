class AddSponsorNameToTours < ActiveRecord::Migration
  def self.up
    add_column :tours, :sponsor_name, :string
  end

  def self.down
    remove_column :tours, :sponsor_name
  end
end
