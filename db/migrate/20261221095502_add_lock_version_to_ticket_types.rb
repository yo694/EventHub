class AddLockVersionToTicketTypes < ActiveRecord::Migration[7.1]
  def change
    add_column :ticket_types, :lock_version, :integer, default: 0, null: false
  end
end
