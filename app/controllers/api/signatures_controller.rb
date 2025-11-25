module Api
  # Utility endpoint to compute HMAC signatures for the popup when Web Crypto is unavailable.
  class SignaturesController < ActionController::API
    def create
      api_key = params[:api_key].to_s
      raw_body = params[:body].to_s

      if api_key.blank? || raw_body.blank?
        render json: { error: "Missing api_key or body" }, status: :bad_request
        return
      end

      render json: { signature: RohoSignature.sign(api_key, raw_body) }
    end
  end
end
