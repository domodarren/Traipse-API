class AddIndexesToAnswers < ActiveRecord::Migration[5.1]
  def change
    add_index :answers, :created_at
    add_index :answers, :updated_at
  end
end
