class CreateHints < ActiveRecord::Migration
  def change
    create_table :hints do |t|
      t.references :challenge, index: true
      t.text :body

      t.timestamps
    end
  end
end
