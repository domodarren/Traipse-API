class AddOrderToSolutions < ActiveRecord::Migration
  def change
    change_column :solutions, :order, :integer, default: 99999
  end
end
