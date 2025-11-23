class AuditLog < ApplicationRecord
  belongs_to :merchant, optional: true

  def self.record!(event_type:, data:, record: nil, merchant: nil)
    create!(
      merchant: merchant,
      record_type: record&.class&.name,
      record_id: record&.id,
      event_type: event_type,
      data: data
    )
  end
end
