class ApplicationController < ActionController::API
  rescue_from ActiveRecord::RecordNotFound, with: :not_found
  rescue_from ActiveRecord::RecordInvalid, with: :unprocessable_entity

  private

  def authenticate!
    token = request.headers["Authorization"]&.split(" ")&.last
    payload = decode_token(token)
    @current_user = User.find(payload["user_id"]) if payload
  rescue ActiveRecord::RecordNotFound
    @current_user = nil
  ensure
    render json: { error: "Unauthorized" }, status: :unauthorized unless @current_user
  end

  def current_user
    @current_user
  end

  def encode_token(payload)
    body = { "user_id" => payload["user_id"], "exp" => 24.hours.from_now.to_i }.to_json
    header = { alg: "HS256", typ: "JWT" }.to_json
    segments = [ base64(header), base64(body) ]
    signature = OpenSSL::HMAC.digest("SHA256", jwt_secret, segments.join("."))
    (segments + [ base64(signature) ]).join(".")
  end

  def decode_token(token)
    return nil if token.blank?
    parts = token.split(".")
    return nil unless parts.length == 3

    signature = OpenSSL::HMAC.digest("SHA256", jwt_secret, parts.first(2).join("."))
    return nil unless secure_compare(signature, Base64.urlsafe_decode64(parts.last))

    payload = JSON.parse(Base64.urlsafe_decode64(parts[1]))
    payload if payload["exp"].to_i > Time.current.to_i
  rescue ArgumentError, JSON::ParserError
    nil
  end

  def jwt_secret
    ENV["JWT_SECRET"].presence ||
      (Rails.env.production? ? raise("JWT_SECRET is required") : "development-only-secret")
  end

  def base64(value)
    Base64.urlsafe_encode64(value, padding: false)
  end

  def secure_compare(left, right)
    ActiveSupport::SecurityUtils.secure_compare(left, right)
  end

  def not_found
    render json: { error: "Not found" }, status: :not_found
  end

  def unprocessable_entity(exception)
    render json: { error: exception.record.errors.full_messages }, status: :unprocessable_entity
  end
end
