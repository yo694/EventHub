class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :events, dependent: :destroy
  has_many :bookings, dependent: :destroy
         
  enum :role, {
    attendee: 0,
    organiser: 1,
    admin: 2
  }
    
  enum :account_status, {
    active: 0,
    deactivated: 1
  }
    
  enum :organiser_approval_status, {
    pending: 0,
    approved: 1,
    rejected: 2
  }

  validates :full_name, presence: true
    
  validates :email, presence: true, uniqueness: { case_sensitive: false }
  validates :phone_number,
                format: { with: /\A[6-9]\d{9}\z/ },
                allow_blank: true
  
  after_create_commit :send_welcome_email

  def organiser_approved?
    organiser? && approved?
  end

  private

  def send_welcome_email
    UserMailer.welcome_email(self).deliver_later
  end
end
