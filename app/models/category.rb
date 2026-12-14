class Category < ApplicationRecord
  validates :name, presence: true,uniqueness:  {case_sensitive: false}
  has_many :events, dependent: :restrict_with_error
end
