# A login session. The raw token is only ever returned once (at login);
# we store just its SHA-256 digest so a DB leak can't be replayed.
class Session < ApplicationRecord
  TTL = 30.days

  belongs_to :user

  scope :active, -> { where("expires_at > ?", Time.current) }

  attr_reader :token

  def self.digest(token) = Digest::SHA256.hexdigest(token.to_s)

  def self.start!(user, user_agent: nil)
    token = SecureRandom.urlsafe_base64(32)
    session = create!(
      user: user,
      token_digest: digest(token),
      expires_at: TTL.from_now,
      last_used_at: Time.current,
      user_agent: user_agent&.truncate(255)
    )
    session.instance_variable_set(:@token, token)
    session
  end

  def self.authenticate(token)
    return nil if token.blank?
    active.includes(:user).find_by(token_digest: digest(token))
  end

  def self.purge_expired! = where("expires_at <= ?", Time.current).delete_all

  def touch_usage!
    update_column(:last_used_at, Time.current) if last_used_at.nil? || last_used_at < 5.minutes.ago
  end
end
