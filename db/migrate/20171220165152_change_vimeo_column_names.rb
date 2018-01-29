class ChangeVimeoColumnNames < ActiveRecord::Migration[5.1]
  def change
    rename_column :challenges, :vimeo, :youtube
    rename_column :locations, :vimeo, :youtube
  end
end
