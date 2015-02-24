class Api::MethodsController < ApplicationController

  skip_before_filter :authenticate_user!, only: [:blob]

  def blob
    @tours = Tour.all
    @locations = Location.all
    @challenges = Challenge.all
    @hints = Hint.all
  end

  # Methods below could but in their own controllers, but keeping them here since it's pretty simple for now.

  def tours
    current_user.tour_ids = params[:ids]
    if current_user.save
      ok
    else
      failed_transaction
    end
  end

  def hints
    current_user.hint_ids = params[:ids]
    if current_user.save
      ok
    else
      failed_transaction
    end
  end

  def answers
    challenge = Challenge.find(params[:challenge_id])
    answer = current_user.answers.build(body: params[:body], challenge: challenge)
    answer.correct = challenge.solutions.map(&:downcase).include?(answer.body.downcase)
    if answer.save
      ok
    else
      failed_transaction
    end
  end

  def player_data
    
  end
end