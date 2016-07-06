class CreateAnswers < ActiveRecord::Migration
  def change
    create_table :answers do |t|
      t.references :user, index: true
      t.references :challenge, index: true
      t.text :body
      t.boolean :correct

      t.timestamps
    end
  end
end
