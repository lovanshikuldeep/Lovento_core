ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    parallelize(workers: :number_of_processors)

    def create_user(role: :user, email: "user#{SecureRandom.hex(3)}@example.com", password: "password123")
      User.create!(name: "Test #{role}", email: email, password: password, role: role)
    end

    def create_product(**attrs)
      Product.create!({ name: "Mushroom #{SecureRandom.hex(3)}", price_per_kg_paise: 30_000 }.merge(attrs))
    end
  end
end

class ActionDispatch::IntegrationTest
  def sign_in(user)
    session = Session.start!(user)
    { "Authorization" => "Bearer #{session.token}" }
  end

  def json = JSON.parse(response.body)

  def shipping(**overrides)
    { shipping_name: "Asha", phone: "9876543210", address_line: "12 Farm Road", city: "Pune",
      state: "Maharashtra", pincode: "411001" }.merge(overrides)
  end
end
