module ApplicationHelper

  def format_time(time)
    if time != nil
      time.strftime("%l:%M %p")
    end
  end

end
