class AddUniqueIndexToBookingsReference < ActiveRecord::Migration[7.1]
  def change
    add_index :bookings, :booking_reference, unique: true
  end
end
