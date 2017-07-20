class AddSolutionsRefToAnswers < ActiveRecord::Migration
  def change
    add_reference :answers, :solution, index: true
  end
end
