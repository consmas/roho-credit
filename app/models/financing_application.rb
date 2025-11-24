class FinancingApplication < ApplicationRecord
  STATUSES = %w[pending submitted forwarded failed].freeze

  belongs_to :merchant
  belongs_to :institution

  attr_accessor :amount_ghs, :monthly_income_ghs

  validates :status, inclusion: { in: STATUSES }
  validates :external_order_id, :currency, presence: true
  validates :amount_cents, presence: true
  validates :customer_first_name, :customer_last_name, :customer_email, :customer_phone, presence: true
  validates :consent_given, acceptance: { accept: true, message: "must be accepted to proceed" }

  before_validation :convert_money_fields
  before_validation :stamp_consent_time

  def stamp_consent_time
    return unless consent_given?
    self.consented_at ||= Time.current
  end

  private

  def convert_money_fields
    self.amount_cents = to_cents(amount_ghs) if amount_cents.blank? && amount_ghs.present?
    if monthly_income_cents.blank? && monthly_income_ghs.present?
      self.monthly_income_cents = to_cents(monthly_income_ghs)
    end
  end

  def to_cents(value)
    return if value.nil?
    bd = BigDecimal(value.to_s)
    (bd * 100).to_i
  rescue ArgumentError
    nil
  end
end
