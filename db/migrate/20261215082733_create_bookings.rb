class CreateBookings < ActiveRecord::Migration[7.1]
  def change
    create_table :bookings do |t|
      t.references :user, null: false, foreign_key: true
      t.references :event, null: false, foreign_key: true
      t.string :booking_reference
      t.decimal :subtotal
      t.decimal :discount_amount
      t.decimal :total_amount
      t.integer :status

      t.timestamps
    end
  end
end
