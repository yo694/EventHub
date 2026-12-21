class Event < ApplicationRecord
  belongs_to :user
  belongs_to :category
  has_many :ticket_types, dependent: :destroy
  has_many :bookings,dependent: :destroy
  has_many :discount_codes, dependent: :destroy

  enum :status, {
    draft: 0,
    published: 1,
    cancelled: 2
  }

  validates :title, :category, :venue, :city, :start_time, :end_time, presence: true

  validate :end_time_after_start_time
  validate :start_time_must_be_in_future, on: :create
  validate :event_duration_within_seven_days
  validate :organiser_must_be_approved_to_publish

  def completed?
    end_time.present? && end_time <= Time.current
  end

  private
  
  def end_time_after_start_time
    return if start_time.blank? || end_time.blank?
    if end_time <= start_time
      errors.add(:end_time, "must be after start time")
    end
  end

  def start_time_must_be_in_future
    return if start_time.blank?
    if start_time <= Time.current
      errors.add(:start_time, "must be in the future")
    end
  end

  def event_duration_within_seven_days
    return if start_time.blank? || end_time.blank?
    if end_time > start_time + 7.days
      errors.add(:end_time, "cannot be more than 7 days after start time")
    end
  end

  def organiser_must_be_approved_to_publish
    return unless published?
    return unless will_save_change_to_status?
    return if user&.organiser_approved?
    errors.add(:status, "can only be published by an approved organiser")
  end

end
