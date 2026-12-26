require "test_helper"

class AuthTest < ActionDispatch::IntegrationTest
  def signup_params(overrides = {})
    {
      name: "Test User",
      email: "test@example.com",
      password: "password123",
      password_confirmation: "password123"
    }.merge(overrides)
  end

  test "signup returns a token and the user" do
    post "/api/v1/signup", params: signup_params, as: :json

    assert_response :created
    body = JSON.parse(response.body)
    assert body["token"].present?
    assert_equal "test@example.com", body["user"]["email"]
    assert_equal "student", body["user"]["role"]
  end

  test "login with the right password returns a token" do
    post "/api/v1/signup", params: signup_params, as: :json
    post "/api/v1/login",
         params: { email: "test@example.com", password: "password123" },
         as: :json

    assert_response :ok
    assert JSON.parse(response.body)["token"].present?
  end

  test "login with a wrong password returns 401" do
    post "/api/v1/signup", params: signup_params, as: :json
    post "/api/v1/login",
         params: { email: "test@example.com", password: "wrong" },
         as: :json

    assert_response :unauthorized
    assert_nil JSON.parse(response.body)["token"]
  end

  test "me returns the user when a valid token is sent" do
    post "/api/v1/signup", params: signup_params, as: :json
    token = JSON.parse(response.body)["token"]

    get "/api/v1/me", headers: { "Authorization" => "Bearer #{token}" }

    assert_response :ok
    assert_equal "test@example.com", JSON.parse(response.body)["email"]
  end

  test "me without a token is rejected" do
    get "/api/v1/me"

    assert_response :unauthorized
  end
end