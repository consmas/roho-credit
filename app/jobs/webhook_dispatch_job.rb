require "net/http"
require "uri"

class WebhookDispatchJob < ApplicationJob
  queue_as :default

  def perform(merchant_id, event_name, payload)
    merchant = Merchant.find(merchant_id)
    return if merchant.webhook_url.blank?

    uri = URI.parse(merchant.webhook_url)
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = uri.scheme == "https"

    body = payload.to_json
    signature = RohoSignature.sign(merchant.webhook_signing_secret, body)

    request = Net::HTTP::Post.new(uri.request_uri)
    request["Content-Type"] = "application/json"
    request["X-Roho-Signature"] = signature
    request.body = body

    response = http.request(request)

    AuditLog.record!(
      merchant: merchant,
      event_type: "webhook.dispatched",
      data: { event: event_name, status: response.code, body: response.body }
    )
  rescue StandardError => e
    AuditLog.record!(
      merchant: merchant,
      event_type: "webhook.failed",
      data: { event: event_name, error: e.message }
    )
  end
end
