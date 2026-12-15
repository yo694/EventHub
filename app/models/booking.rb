class Booking < ApplicationRecord
  belongs_to :user
  belongs_to :event

  has_many :booking_items, dependent: :destroy

  accepts_nested_attributes_for :booking_items,
    reject_if: ->(attributes) {
      attributes["quantity"].blank? || attributes["quantity"].to_i <= 0
    }

  enum :status, {
    active: 0,
    cancelled: 1
  }

  after_initialize :set_default_status, if: :new_record?

  before_validation :generate_booking_reference, on: :create
  before_validation :calculate_booking_amounts

  validates :booking_reference, presence: true, uniqueness: true

  validate :check_booking_eligibility
  validate :total_quantity_between_one_and_six

  private

  def set_default_status
    self.status ||= :active
  end

  def generate_booking_reference
    self.booking_reference ||= "EVH-#{SecureRandom.alphanumeric(6).upcase}"
  end

  def calculate_booking_amounts
    self.subtotal = booking_items.sum do |item|
      item.ticket_type&.price.to_d * item.quantity.to_i
    end

    self.discount_amount ||= 0
    self.total_amount = subtotal - discount_amount
  end

  def check_booking_eligibility
    errors.add(:event, "is not published") unless event&.published?

    if event&.start_time && event.start_time <= Time.current
      errors.add(:event, "has already started")
    end

    if user && event && user_id == event.user_id
      errors.add(:user, "cannot book their own event")
    end

    if active? && user && event
      existing_booking = user.bookings.where(
        event: event,
        status: :active
      )

      existing_booking = existing_booking.where.not(id: id) if persisted?

      if existing_booking.exists?
        errors.add(:user, "already has an active booking for this event")
      end
    end
  end

  def total_quantity_between_one_and_six
    total = booking_items.sum { |item| item.quantity.to_i }

    unless total.between?(1, 6)
      errors.add(:base, "You can book between 1 and 6 seats only")
    end
  end
end
