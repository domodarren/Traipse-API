json.(solution, :id, :correct, :text)
if solution.image?
  json.image mobile_url(solution.image.url(:large))
end