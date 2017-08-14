module MapMarkerHelper
    def area_map_markers(locations)
        if locations
            array = (0...locations.length).to_a
            array.map{ |i| "{ lat: #{locations[i].lat}, lng: #{locations[i].lng}, marker_title: \"#{escape_javascript(locations[i].name)}\"}" }.join(', ').html_safe
        else
            ""
        end
    end

    def tour_map_markers(locations)
        if locations
            array = (0...locations.length).to_a
            array.map{ |i| "{ lat: #{@tour.locations[i].lat}, lng: #{locations[i].lng}, marker_title: \"#{escape_javascript(locations[i].name)}\"}" }.join(', ').html_safe
        else
            ""
        end
    end    
      
    def tour_map_polylines(locations)
        if locations
            l_array = (0...locations.length).to_a
            l_array.map{ |i| "{ lat: #{locations[i].lat}, lng: #{locations[i].lng} }" }.join(', ').html_safe
        else
            ""
        end
    end    
        
    def location_map_marker(location)
        if location.lat
            "{lat: #{location.lat}, lng: #{location.lng}, marker_title: \"#{escape_javascript(location.name)}\"}".html_safe
        else
            ""
        end    
    end
    
    def area_map_circle(area)
        if area.radius_miles
            "{ lat: #{area.lat}, lng: #{area.lng}, radius: #{area.radius_miles * 1609.34}}".html_safe
        else
            ""
        end
    end
end
