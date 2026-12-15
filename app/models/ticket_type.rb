class TicketType < ApplicationRecord
  belongs_to :event
  has_many :booking_items, dependent: :destroy

  validates :name, presence: true,uniqueness: {scope: :event_id, case_sensitive: false }
  validates :price, numericality: {greater_than_or_equal_to: 0}
  validates :total_seats, numericality: {greater_than: 0}
end
