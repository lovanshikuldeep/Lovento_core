class User < ApplicationRecord
  has_secure_password

  has_many :sessions, dependent: :destroy
  has_many :orders, dependent: :restrict_with_error

  enum :role, { user: 0, admin: 1 }, default: :user

  normalizes :email, with: ->(e) { e.strip.downcase }
  normalizes :name, with: ->(n) { n.strip }
  normalizes :phone, with: ->(p) { p.to_s.strip.presence }

  validates :name, presence: true, length: { maximum: 100 }
  validates :email, presence: true, uniqueness: true,
                    format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 8, maximum: 72 }, if: -> { password.present? || new_record? }
  validates :phone, format: { with: /\A[0-9+\-\s]{7,15}\z/ }, allow_nil: true
end
