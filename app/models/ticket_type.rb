class TicketType < ApplicationRecord
  belongs_to :event

  has_many :booking_items, dependent: :restrict_with_error

  validates :name, presence: true,
                   uniqueness: {
                     scope: :event_id,
                     case_sensitive: false
                   }

  validates :price, numericality: {
    greater_than_or_equal_to: 0
  }

  validates :total_seats, numericality: {
    only_integer: true,
    greater_than: 0
  }

  validate :total_seats_cannot_be_less_than_booked_seats

  def booked_seats
    booking_items
      .joins(:booking)
      .where(bookings: { status: :active })
      .sum(:quantity)
  end

  def available_seats
    total_seats - booked_seats
  end

  private

  def total_seats_cannot_be_less_than_booked_seats
    return if total_seats.nil?

    if total_seats < booked_seats
      errors.add(:total_seats, "cannot be less than already booked seats")
    end
  end
end
