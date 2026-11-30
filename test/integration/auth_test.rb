require "test_helper"

class AuthTest < ActionDispatch::IntegrationTest
  test "register creates a regular user and returns a token" do
    post "/api/v1/auth/register", params: { user: { name: "Ravi", email: "ravi@example.com", password: "password123", role: "admin" } }, as: :json
    assert_response :created
    assert json["token"].present?
    assert_equal "user", json["user"]["role"], "role must not be client-controlled"
  end

  test "register validates input" do
    post "/api/v1/auth/register", params: { user: { name: "", email: "bad", password: "x" } }, as: :json
    assert_response :unprocessable_entity
    assert json["details"].key?("email")
  end

  test "login succeeds with right password and fails with wrong one" do
    create_user(email: "a@example.com", password: "password123")
    post "/api/v1/auth/login", params: { email: "A@example.com", password: "password123" }, as: :json
    assert_response :ok
    token = json["token"]

    get "/api/v1/auth/me", headers: { "Authorization" => "Bearer #{token}" }
    assert_response :ok
    assert_equal "a@example.com", json["user"]["email"]

    post "/api/v1/auth/login", params: { email: "a@example.com", password: "nope" }, as: :json
    assert_response :unauthorized
  end

  test "logout revokes the token" do
    headers = sign_in(create_user)
    delete "/api/v1/auth/logout", headers: headers
    assert_response :no_content
    get "/api/v1/auth/me", headers: headers
    assert_response :unauthorized
  end

  test "expired sessions are rejected" do
    user = create_user
    headers = sign_in(user)
    user.sessions.update_all(expires_at: 1.minute.ago)
    get "/api/v1/auth/me", headers: headers
    assert_response :unauthorized
  end

  test "stored token is hashed" do
    session = Session.start!(create_user)
    assert_not_equal session.token, session.token_digest
    assert_nil Session.find_by(token_digest: session.token)
  end
end
