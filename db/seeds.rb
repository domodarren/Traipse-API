# Load up dummy data for development
# if Rails.env.development?
  user = User.create(email: 'u@u.com', password: 'password', password_confirmation: 'password', admin: true)

  tour = Tour.create(name: 'Something is brewing', description: 'Let\'s get wasted!', duration: 0.5)
  location11 = Location.create(tour: tour, name: 'Tour 1 The Bar 1', description: 'A nondescript place where people drink', address: '2 Drunk Pl', lat: 35.793863, lng: -78.850101, difficulty: 4)
  location12 = Location.create(tour: tour, name: 'Tour 1 The Bar 2', description: 'A nondescript place where people drink', address: '4 Drunk Pl', lat: 35.793900, lng: -78.850101, difficulty: 1)
  regular_challenge11 = Challenge.create(location: location11, question: 'What color is beer?', solutions: ['brown', 'yellow'])
  regular_challenge12 = Challenge.create(location: location11, question: 'What color is beer?', solutions: ['brown', 'yellow'])
  regular_challenge13 = Challenge.create(location: location12, question: 'What color is beer?', solutions: ['brown', 'yellow'])
  regular_hint11 = Hint.create(challenge: regular_challenge11, body: 'Not red')
  bonus_hint11 = Hint.create(challenge: regular_challenge11, body: 'Foo', bonus: true)
  regular_hint12 = Hint.create(challenge: regular_challenge12, body: 'Not red')
  bonus_hint12 = Hint.create(challenge: regular_challenge12, body: 'Foo', bonus: true)
  regular_hint13 = Hint.create(challenge: regular_challenge13, body: 'Not red')
  bonus_hint13 = Hint.create(challenge: regular_challenge13, body: 'Foo', bonus: true)
  bonus_challenge = Challenge.create(tour: tour, solutions: ['blue', 'carolina'])

  tour2 = Tour.create(name: 'Something is brewing 2', description: 'Let\'s get wasted!', duration: 0.5)
  location2 = Location.create(tour: tour2, name: 'The Bar 2', description: 'A nondescript place where people drink', address: '2 Drunk Pl', lat: 35.793863, lng: -78.850101, difficulty: 5)
  regular_challenge2 = Challenge.create(location: location2, question: 'What color is beer?', solutions: ['brown', 'yellow'])
  bonus_challenge2 = Challenge.create(tour: tour2, question: 'What color is the sky?', solutions: ['blue', 'carolina'])
  regular_hint2 = Hint.create(challenge: regular_challenge2, body: 'Not red')
  bonus_hint2 = Hint.create(challenge: regular_challenge2, body: 'Foo', bonus: true)

  tour3 = Tour.create(name: 'Something is brewing 3', description: 'Let\'s get wasted!', duration: 0.5)
  location3 = Location.create(tour: tour3, name: 'The Bar 3', description: 'A nondescript place where people drink', address: '2 Drunk Pl', lat: 35.793863, lng: -78.850101, difficulty: 3)
  regular_challenge3 = Challenge.create(location: location3, question: 'What color is beer?', solutions: ['brown', 'yellow'])
  bonus_challenge3 = Challenge.create(tour: tour3, question: 'What color is the sky?', solutions: ['blue', 'carolina'])
  regular_hint3 = Hint.create(challenge: regular_challenge3, body: 'Not red')
  bonus_hint3 = Hint.create(challenge: regular_challenge3, body: 'Foo', bonus: true)

  puts "User auth token: #{user.authentication_token}"
# end
