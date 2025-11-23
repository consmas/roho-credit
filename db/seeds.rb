require "securerandom"

institutions = [
  { name: "Atlantic Trust Bank", contact_email: "credit@atlantictrust.example" },
  { name: "Sunrise Savings", contact_email: "onboarding@sunrisesavings.example" },
  { name: "Northern Microfinance", contact_email: "credit@northernmf.example" }
]

institutions.each do |attrs|
  Institution.find_or_create_by!(name: attrs[:name]) do |institution|
    institution.contact_email = attrs[:contact_email]
    institution.active = true
  end
end

merchant = Merchant.find_or_create_by!(name: "Sandbox Merchant") do |m|
  m.webhook_url = "https://merchant.example/webhooks/roho"
end

if merchant.api_key.blank? || merchant.webhook_signing_secret.blank?
  merchant.ensure_credentials
  merchant.save!
end

puts "Seeded Merchant API key: #{merchant.api_key}"
puts "Seeded Merchant webhook signing secret: #{merchant.webhook_signing_secret}"
