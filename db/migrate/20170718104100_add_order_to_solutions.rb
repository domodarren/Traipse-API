class AddOrderToSolutions < ActiveRecord::Migration[4.2]
  def change
    change_column :solutions, :order, :integer, default: 99999
  end
end
