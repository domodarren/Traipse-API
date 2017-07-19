json.(solution, :id, :correct, :text)
if solution.image?
  json.image solution.image.url(:large)
end