class User < ApplicationRecord
  has_secure_password reset_token: false
  has_many :memberships
  has_many :organizations, through: :memberships

  normalizes :email, with: ->(email) { email.strip.downcase }
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
end
