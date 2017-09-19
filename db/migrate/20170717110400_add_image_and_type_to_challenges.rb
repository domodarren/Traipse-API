class AddImageAndTypeToChallenges < ActiveRecord::Migration[4.2]
  def self.up
    
    execute <<-SQL
      CREATE TYPE challenge_type AS ENUM ('text', 'numeric', 'numeric_dials', 'numeric_bikelock', 'multiple_choice', 'image_reveal', 'order_horizontal', 'order_vertical');
    SQL
    
    add_column :challenges, :challenge_type, :challenge_type, null: false, default: 'text', index: true
    
    add_column :challenges, :image_file_name, :string
    add_column :challenges, :image_content_type, :string
    add_column :challenges, :image_file_size, :integer
  end

  def self.down
    remove_column :challenges, :type
    
    execute <<-SQL
      DROP TYPE challenge_type;
    SQL
    
    remove_column :challenges, :image_file_name
    remove_column :challenges, :image_content_type
    remove_column :challenges, :image_file_size
  end
end
