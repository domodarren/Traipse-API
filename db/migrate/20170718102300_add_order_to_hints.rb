class AddOrderToHints < ActiveRecord::Migration
  def change
    add_column :hints, :order, :integer, default: 99999
  end
end
