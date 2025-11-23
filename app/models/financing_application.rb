class FinancingApplication < ApplicationRecord
  STATUSES = %w[pending submitted forwarded failed].freeze

  belongs_to :merchant
  belongs_to :institution

  validates :status, inclusion: { in: STATUSES }
  validates :external_order_id, :amount_cents, :currency, presence: true
  validates :customer_first_name, :customer_last_name, :customer_email, :customer_phone, presence: true
  validates :consent_given, acceptance: { accept: true, message: "must be accepted to proceed" }

  before_validation :stamp_consent_time

  def stamp_consent_time
    return unless consent_given?
    self.consented_at ||= Time.current
  end
end
