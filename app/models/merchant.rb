class Merchant < ApplicationRecord
  has_many :financing_applications, dependent: :destroy
  has_many :audit_logs, dependent: :destroy

  before_validation :ensure_credentials

  scope :active, -> { where(active: true) }

  validates :name, presence: true
  validates :api_key, presence: true, uniqueness: true
  validates :webhook_signing_secret, presence: true

  def active?
    active
  end

  def ensure_credentials
    self.api_key ||= SecureRandom.hex(24)
    self.webhook_signing_secret ||= SecureRandom.hex(24)
  end
end
