class Booking < ApplicationRecord
  belongs_to :user
  belongs_to :event

  has_many :booking_items, dependent: :destroy

  enum :status, {
    active: 0,
    cancelled: 1
  }

  before_validation :generate_booking_reference, on: :create

  validates :booking_reference, presence: true, uniqueness: true

  validate :check_booking_eligibility
  validate :total_quantity_between_one_and_six

  private

  def generate_booking_reference
    self.booking_reference ||= "EVH-#{SecureRandom.alphanumeric(6).upcase}"
  end

  def check_booking_eligibility
    errors.add(:event, "is not published") unless event&.published?

    if event && event.start_time <= Time.current
      errors.add(:event, "has already started")
    end

    if event && event.cancelled?
      errors.add(:event, "is cancelled")
    end

    if event && event.completed?
      errors.add(:event, "has already completed")
    end

    if event && user_id == event.user_id
      errors.add(:user, "cannot book their own event")
    end

    if user && event && user.bookings.where(event: event, status: :active).exists?
      errors.add(:user, "already has an active booking for this event")
    end
  end

  def total_quantity_between_one_and_six
    total = booking_items.sum { |item| item.quantity.to_i }

    unless total.between?(1, 6)
      errors.add(:base, "You can book between 1 and 6 seats only")
    end
  end
end
