class Booking < ApplicationRecord
  belongs_to :user
  belongs_to :event
  belongs_to :discount_code, optional: true

  has_many :booking_items, dependent: :destroy
  attr_accessor :discount_code_text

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
  before_validation :apply_discount_code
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

  def apply_discount_code
    return if discount_code_text.blank?

    entered_code = discount_code_text.strip.upcase
    selected_code = event&.discount_codes&.find_by(code: entered_code)

    unless selected_code
      errors.add(:discount_code_text, "is invalid for this event")
      self.discount_code = nil
      return
    end

    if !selected_code.active?
      errors.add(:discount_code_text, "is inactive")
    elsif selected_code.expires_at <= Time.current
      errors.add(:discount_code_text, "has expired")
    elsif selected_code.used_count >= selected_code.max_uses
      errors.add(:discount_code_text, "has reached its usage limit")
    else
      self.discount_code = selected_code
    end
  end

  def calculate_booking_amounts
    self.subtotal = booking_items.sum do |item|
      item.ticket_type&.price.to_d * item.quantity.to_i
    end

    if discount_code
      self.discount_amount = subtotal * discount_code.discount_percentage / 100
    else
      self.discount_amount = 0
    end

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