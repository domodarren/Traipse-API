# Load up dummy data for development
if Rails.env.development?
  user = User.create(email: 'anthonylebrun@gmail.com', password: 'password', password_confirmation: 'password')
  tour = Tour.create(name: 'Something is brewing', description: 'Let\'s get wasted!', duration: 0.5)
  location = Location.create(name: 'The Bar', description: 'A nondescript place where people drink', address: '2 Drunk Pl', lat: 19251.35, lng: 19456.20)
  LocationTour.create(tour: tour, location: location)
  regular_challenge = Challenge.create(tour: tour, location: location, question: 'What color is beer?', solutions: ['brown, yellow'])
  bonus_challenge = Challenge.create(tour: tour, question: 'What color is the sky?', solutions: ['blue', 'carolina'])
  regular_hint = Hint.create(challenge: regular_challenge, body: 'Not red')
  bonus_hint = Hint.create(challenge: bonus_challenge, body: 'Not green')
  puts "User auth token: #{user.authentication_token}"
end