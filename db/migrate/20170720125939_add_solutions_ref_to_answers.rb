class AddSolutionsRefToAnswers < ActiveRecord::Migration[4.2]
  def change
    add_reference :answers, :solution, index: true
  end
end
