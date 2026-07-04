# frozen_string_literal: true

class AuthToken < ApplicationRecord
  belongs_to :user
  has_secure_token :token

  scope :active, -> { where(expires_at: Time.current..) }

  def expired?
    expires_at < Time.current
  end
end
