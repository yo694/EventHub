class DiscountCode < ApplicationRecord
  belongs_to :event

  before_validation :normalize_code

  validates :code, presence: true,uniqueness: {scope: :event_id,case_sensitive: false }
  validates :discount_percentage,numericality: {only_integer: true,greater_than_or_equal_to: 1, less_than_or_equal_to: 100 }
  validates :max_uses, numericality: {only_integer: true,greater_than: 0}
  validates :used_count, numericality: {only_integer: true,greater_than_or_equal_to: 0}
  validates :expires_at, presence: true

  private

  def normalize_code
    self.code = code.to_s.strip.upcase
  end
end