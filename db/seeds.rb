# Load up dummy data for development
# if Rails.env.development?
  traipse_admin = User.create(email: 'traipse_admin@test.com', password: 'password', password_confirmation: 'password', admin: true, traipse_admin: true)
  admin = User.create(email: 'admin@test.com', name: 'James Wylie', password: 'password', password_confirmation: 'password', admin: true, traipse_admin: false)
  test00 = User.create(email: 'test00@test.com', password: 'password', password_confirmation: 'password', admin: false, traipse_admin: false)
  test01 = User.create(email: 'test01@test.com', password: 'password', password_confirmation: 'password', admin: false, traipse_admin: false)
  test02 = User.create(email: 'test02@test.com', password: 'password', password_confirmation: 'password', admin: false, traipse_admin: false)

  ## Area 1
  area1 = Area.create(name: "Virginia")
  area2 = Area.create(name: "Texas")

  ## Tour 1
  tour1 = Tour.create(area: area1, name: 'Something is brewing', description: 'Let\'s get wasted!', duration: 0.5)

  ## Location 1
  location1 = Location.create(area: area1, name: 'The Thirsty Pirate', description: 'Where thirsty pirates like to drink and sing', address: '2 Drunk Pl Raleigh, NC', lat: 38.910823, lng: -77.043703, difficulty: 4, approved: false)

  regular_challenge1 = Challenge.create(location: location1, question: 'Under the moon but above the sea, what bird flies ever happily?', solutions: ['seagull', 'gull'], difficulty: 3, success_text: "Argggggh, you did it!")
  regular_hint1 = Hint.create(challenge: regular_challenge1, body: "Black and white, these birds run when humans come nearby in fright")
  bonus_hint1 = Hint.create(challenge: regular_challenge1, body: "Give these birds bread and they'll beg for more or scream 'OFF WITH YER HEAD'", bonus: true)

  regular_challenge2 = Challenge.create(location: location1, question: 'I spy, with my sole pirate eye, a mammal perched atop the lookout post up high', solutions: ['monkey', 'chimp'], difficulty: 4, success_text: "Nice job! Poly want a banana?")
  regular_hint2 = Hint.create(challenge: regular_challenge2, body: "High in the trees, this animal soars through the branches with ease")
  bonus_hint2 = Hint.create(challenge: regular_challenge2, body: "It's not a bird, nor a bird, but an animal that goes 'OOO OOO EEE EEE'", bonus: true)

  ## Location 2
  location2 = Location.create(area: area2, name: 'The Ship of Plundering', description: 'The pirates plundering hideaway', address: '7 At Sea Rd., Atlantic Ocean', lat: 38.908455, lng: -77.044043, difficulty: 3, approved: true)

  regular_challenge3 = Challenge.create(location: location2, question: "Yeee plunder meee booty and you'll be sentenced to this piratey-est punishment", solutions: ['walk the plank', 'plank'], difficulty: 5, success_text: "Yee bastard, good job!")
  regular_hint3 = Hint.create(challenge: regular_challenge3, body: "Standing here will have you crying in fear")
  bonus_hint3 = Hint.create(challenge: regular_challenge3, body: "Take one step further and you'll fall into the ocean to join the sharks and never see yee mother", bonus: true)

  regular_challenge4 = Challenge.create(location: location2, question: "To the left, and to the right, we try to dodge these large black balls in sea dog fights", solutions: ['cannonball', 'cannon ball', 'ball'], difficulty: 2, success_text: "Blast! Bravo bravo!")
  regular_hint3 = Hint.create(challenge: regular_challenge4, body: "It's big, black and not whatever you're thinking right now.")
  bonus_hint3 = Hint.create(challenge: regular_challenge4, body: "Take one of these to your broadside and you'll sink to the bottom to join the sea floor as its bride", bonus: true)

  bonus_challenge = Challenge.create(tour: tour1, question: "What's black with a feather that can be lost with the heavy weather?", solutions: ['hat', 'pirate hat'], difficulty: 4, success_text: "Kaaaaboooooom you did it!")

  ## assign loc 1 and 2 to tour 1
  tour1.tour_locations.create(location_id: location1.id)
  tour1.tour_locations.create(location_id: location2.id)

  ## Location 3 of no tour
  location3 = Location.create(area: area1, name: 'No tour no problems', description: 'This location has no tour', address: '2121 p st nw, washington dc 20037', lat: 38.909704, lng: -77.047143, difficulty: 2, approved: true)

  regular_challenge4 = Challenge.create(location: location3, question: "Question: yes?", solutions: ['yes'], difficulty: 1, success_text: "YES!")
  regular_hint4 = Hint.create(challenge: regular_challenge4, body: "y-e-s")


  ## Tour 2
  tour2 = Tour.create(area: area2, name: 'Is this real life?', description: 'Meoooooowww!', duration: 0.5)

  tour2.tour_locations.create(location_id: location1.id)
  ## Tour 2
  # tour2 = Tour.create(name: 'Something is brewing 2', description: 'Let\'s get wasted!', duration: 0.5)
  # location2 = Location.create(tour: tour2, name: 'The Bar 2', description: 'A nondescript place where people drink', address: '2 Drunk Pl', lat: 35.793863, lng: -78.850101, difficulty: 5)
  # regular_challenge2 = Challenge.create(location: location2, question: 'What color is beer?', solutions: ['brown', 'yellow'])
  # bonus_challenge2 = Challenge.create(tour: tour2, question: 'What color is the sky?', solutions: ['blue', 'carolina'])
  # regular_hint2 = Hint.create(challenge: regular_challenge2, body: 'Not red')
  # bonus_hint2 = Hint.create(challenge: regular_challenge2, body: 'Foo', bonus: true)
  #
  # tour3 = Tour.create(name: 'Something is brewing 3', description: 'Let\'s get wasted!', duration: 0.5)
  # location3 = Location.create(tour: tour3, name: 'The Bar 3', description: 'A nondescript place where people drink', address: '2 Drunk Pl', lat: 35.793863, lng: -78.850101, difficulty: 3)
  # regular_challenge3 = Challenge.create(location: location3, question: 'What color is beer?', solutions: ['brown', 'yellow'])
  # bonus_challenge3 = Challenge.create(tour: tour3, question: 'What color is the sky?', solutions: ['blue', 'carolina'])
  # regular_hint3 = Hint.create(challenge: regular_challenge3, body: 'Not red')
  # bonus_hint3 = Hint.create(challenge: regular_challenge3, body: 'Foo', bonus: true)

  # puts "User auth token: #{user.authentication_token}"
# end
