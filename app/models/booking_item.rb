class BookingItem < ApplicationRecord
  belongs_to :booking
  belongs_to :ticket_type

  validates :quantity, numericality: {
    only_integer: true,
    greater_than: 0
  }

  validates :price, numericality: {
    greater_than_or_equal_to: 0
  }

  validate :quantity_cannot_exceed_available_seats

  private

  def quantity_cannot_exceed_available_seats
    return unless ticket_type && quantity.present?
    return unless quantity.positive?

    if quantity > ticket_type.available_seats
      errors.add(:quantity, "exceeds available seats")
    end
  end
end
