class ConvertTourStartData < ActiveRecord::Migration
  def change
    Tour.all.each do |tour|
      tour.locations.each do |location|
        if location.start 
          tour.start = location.id
          tour.save
        end
      end
    end
  end
end
