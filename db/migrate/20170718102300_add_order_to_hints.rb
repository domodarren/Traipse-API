class AddOrderToHints < ActiveRecord::Migration[4.2]
  def change
    add_column :hints, :order, :integer, default: 99999
  end
end
