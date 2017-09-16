class AddSolutionsRefToAnswers < ActiveRecord::Migration[4.1]
  def change
    add_reference :answers, :solution, index: true
  end
end
