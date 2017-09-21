module ApplicationHelper

  def format_time(time)
    if time != nil
      time.strftime("%l:%M %p")
    end
  end
  
  def sortable(column, title = nil)
    title ||= column.titleize
    css_class = column == sort_column ? "current #{sort_direction}" : nil
    direction = column == sort_column && sort_direction == "asc" ? "desc" : "asc"
    #link_to title, {:sort => column, :direction => direction}, {:class => css_class}
    if css_class.nil?
      link_to "#{title}".html_safe, {:sort => column, :direction => direction, :search => the_query}, {:class => css_class}
    else
      link_to "#{title} <i class='#{direction == "desc" ? "fa fa-chevron-down" : "fa fa-chevron-up"}'></i>".html_safe, {:sort => column, :direction => direction, :search => the_query}, {:class => css_class}
    end
  end
  
  def mobile_url(url)
    if url.include? "missing.png"
      "assets/images/missing/"+url
    else
      url
    end
  end
end
