require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "email is normalised and unique" do
    create_user(email: "Foo@Example.com")
    assert_equal "foo@example.com", User.last.email
    dup = User.new(name: "x", email: "foo@example.com", password: "password123")
    assert_not dup.valid?
  end

  test "defaults to the user role" do
    assert create_user.user?
  end

  test "short passwords are rejected" do
    assert_not User.new(name: "x", email: "a@b.co", password: "short").valid?
  end
end
