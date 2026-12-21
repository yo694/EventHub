class AddDiscountCodeToBookings < ActiveRecord::Migration[7.1]
  def change
    add_reference :bookings, :discount_code, null: true, foreign_key: true
  end
end
