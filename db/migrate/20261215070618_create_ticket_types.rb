class CreateTicketTypes < ActiveRecord::Migration[7.1]
  def change
    create_table :ticket_types do |t|
      t.references :event, null: false, foreign_key: true
      t.string :name
      t.decimal :price
      t.integer :total_seats

      t.timestamps
    end
  end
end
