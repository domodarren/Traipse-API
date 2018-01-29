class CreateCustomTraipses < ActiveRecord::Migration[5.1]
  def change
    create_table :custom_traipses do |t|
      t.string :name
      t.string :description
      t.references :area, foreign_key: true
      t.references :user, foreign_key: true
      t.boolean :shared
      t.references :challenge, foreign_key: true

      t.timestamps
    end
  end
end
