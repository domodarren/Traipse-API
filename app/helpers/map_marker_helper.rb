module MapMarkerHelper
    def area_map_markers(locations)
      array = (0...locations.length).to_a
      array.map{ |i| "{ lat: #{locations[i].lat}, lng: #{locations[i].lng}, marker_title: \"#{escape_javascript(locations[i].name)}\"}" }.join(', ').html_safe
    end

    def tour_map_markers(locations)
        array = (0...locations.length).to_a
        array.map{ |i| "{ lat: #{@tour.locations[i].lat}, lng: #{locations[i].lng}, marker_title: \"#{escape_javascript(locations[i].name)}\"}" }.join(', ').html_safe
    end    
      
    def tour_map_polylines(locations)
        l_array = (0...locations.length).to_a
        l_array.map{ |i| "{ lat: #{locations[i].lat}, lng: #{locations[i].lng} }" }.join(', ').html_safe
    end    
        
    def location_map_marker(location)
        "{lat: #{location.lat}, lng: #{location.lng}, marker_title: \"#{escape_javascript(location.name)}\"}".html_safe
    end
        
end
