class BookingItem < ApplicationRecord
  belongs_to :booking
  belongs_to :ticket_type

  before_validation :set_ticket_price, on: :create

  validates :quantity, numericality: {
    only_integer: true,
    greater_than: 0
  }

  validates :price, numericality: {
    greater_than_or_equal_to: 0
  }

  validate :quantity_cannot_exceed_available_seats
  validate :ticket_type_belongs_to_booking_event

  private

  def set_ticket_price
    self.price = ticket_type.price if ticket_type
  end

  def quantity_cannot_exceed_available_seats
    return unless ticket_type && quantity.present?
    return unless quantity.positive?

    if quantity > ticket_type.available_seats
      errors.add(:quantity, "exceeds available seats")
    end
  end

  def ticket_type_belongs_to_booking_event
    return unless booking && ticket_type

    unless ticket_type.event_id == booking.event_id
      errors.add(:ticket_type, "does not belong to this event")
    end
  end
end
