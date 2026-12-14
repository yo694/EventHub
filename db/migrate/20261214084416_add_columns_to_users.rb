class AddColumnsToUsers < ActiveRecord::Migration[7.1]
  def change
    add_column :users, :full_name, :string
    add_column :users, :phone_number, :string
    add_column :users, :role, :integer, default: 0, null: false
    add_column :users, :account_status, :integer , default: 0, null: false
    add_column :users, :organiser_approval_status, :integer , default: 0, null: false
    add_column :users, :rejection_reason, :text
  
  end
end