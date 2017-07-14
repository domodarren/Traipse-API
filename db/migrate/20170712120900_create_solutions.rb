class CreateSolutions < ActiveRecord::Migration
  def change
    create_table :solutions do |s|
      s.references :challenge, index: true
      s.boolean :correct, default: true
      s.integer :order, default: 0
      s.string :text
      s.timestamps
    end
  end
end
