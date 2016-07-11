showOrHideLocations = ->
  $('#tour-locations input[type=checkbox]').on 'change', (e) ->
    checkbox = $(e.target)

    $("#location_#{checkbox.val()}").slideToggle 500, (e) ->
      $(this).find(':input').each (i, input) ->
        $(input).prop 'disabled', !checkbox.is(':checked')

  $('a.location.remove_fields').on 'click', (e) ->
    locationId = $(e.target).data('location-id')
    $("input.location[type=checkbox][value=#{locationId}]").prop checked: false, disabled: true

$(document).on 'ready', showOrHideLocations
$(document).on 'page:load', showOrHideLocations
