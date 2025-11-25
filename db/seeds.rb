require "securerandom"

institutions = [
  { name: "Ecobank Ghana PLC", contact_email: "credit@ecobankghana.example" }
]

# Deactivate any other institutions and ensure our single institution is present/renamed.
Institution.where.not(name: institutions.first[:name]).update_all(active: false)

attrs = institutions.first
institution = Institution.find_or_initialize_by(name: ["Atlantic Trust Bank", attrs[:name]])
institution.name = attrs[:name]
institution.contact_email = attrs[:contact_email]
institution.active = true
institution.save!

merchant = Merchant.find_or_create_by!(name: "Sandbox Merchant") do |m|
  m.webhook_url = "https://merchant.example/webhooks/roho"
end

if merchant.api_key.blank? || merchant.webhook_signing_secret.blank?
  merchant.ensure_credentials
  merchant.save!
end

puts "Seeded Merchant API key: #{merchant.api_key}"
puts "Seeded Merchant webhook signing secret: #{merchant.webhook_signing_secret}"
