require "openssl"
require "base64"

class RohoSignature
  def self.sign(secret, payload)
    digest = OpenSSL::HMAC.digest("SHA256", secret.to_s, payload.to_s)
    Base64.strict_encode64(digest)
  end

  def self.secure_compare(a, b)
    return false if a.blank? || b.blank? || a.bytesize != b.bytesize
    ActiveSupport::SecurityUtils.secure_compare(a, b)
  end
end
