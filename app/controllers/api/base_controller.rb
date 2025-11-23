module Api
  class BaseController < ApplicationController
    before_action :authenticate_merchant!

    attr_reader :current_merchant

    private

    def authenticate_merchant!
      api_key = bearer_token
      render_unauthorized("Missing API key") && return if api_key.blank?

      @current_merchant = Merchant.active.find_by(api_key: api_key)
      render_unauthorized("Invalid API key") && return unless @current_merchant

      verify_signature!(api_key)
    end

    def bearer_token
      auth_header = request.authorization.to_s
      return auth_header.split(" ").last if auth_header.start_with?("Bearer ")
      nil
    end

    def verify_signature!(secret)
      provided = request.headers["X-Roho-Signature"].to_s
      # In development/testing, allow calls without signature to simplify manual testing.
      return if provided.blank? && !Rails.env.production?
      expected = RohoSignature.sign(secret, request.raw_post.to_s)
      return if RohoSignature.secure_compare(expected, provided)

      render_unauthorized("Invalid signature")
    end

    def render_unauthorized(message)
      render json: { error: message }, status: :unauthorized
    end
  end
end
