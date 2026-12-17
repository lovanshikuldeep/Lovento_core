require "test_helper"

class OrdersTest < ActionDispatch::IntegrationTest
  setup do
    @user = create_user
    @mushroom = create_product(name: "Mushroom", price_per_kg_paise: 32_000)
    @peas = create_product(name: "Green Peas", price_per_kg_paise: 16_000)
  end

  def place(items, headers: sign_in(@user), **ship)
    post "/api/v1/orders", params: { order: shipping(**ship).merge(items: items) }, as: :json, headers: headers
  end

  test "requires sign in" do
    place([ { product_id: @mushroom.id, grams: 200 } ], headers: {})
    assert_response :unauthorized
  end

  test "places an order priced from the database" do
    place([ { product_id: @mushroom.id, grams: 200 }, { product_id: @peas.id, grams: 500 } ])
    assert_response :created
    assert_equal 6_400 + 8_000, json["order"]["total_paise"]
    assert_equal 2, json["order"]["items"].size
    assert_match(/\ALV-\d{6}-[A-Z0-9]{5}\z/, json["order"]["number"])
  end

  test "queues a confirmation email to the customer when an order is placed" do
    assert_enqueued_emails 1 do
      place([ { product_id: @mushroom.id, grams: 200 } ])
    end
    assert_response :created

    perform_enqueued_jobs
    mail = ActionMailer::Base.deliveries.last
    assert_equal [ @user.email ], mail.to
    assert_includes mail.subject, json["order"]["number"]
  end

  test "no email is queued when the order is rejected" do
    assert_no_enqueued_emails do
      place([ { product_id: @mushroom.id, grams: 150 } ])
    end
    assert_response :unprocessable_entity
  end

  test "an email problem does not fail the order" do
    OrderMailer.define_singleton_method(:confirmation) { |_order| raise "SMTP is down" }
    place([ { product_id: @mushroom.id, grams: 200 } ])

    assert_response :created
    assert_equal 1, Order.count
  ensure
    OrderMailer.singleton_class.send(:remove_method, :confirmation)
  end

  test "client supplied prices are ignored" do
    place([ { product_id: @mushroom.id, grams: 1000, price_per_kg_paise: 1, line_total_paise: 1 } ])
    assert_response :created
    assert_equal 32_000, json["order"]["total_paise"]
  end

  test "rejects quantities below 200 grams" do
    place([ { product_id: @mushroom.id, grams: 150 } ])
    assert_response :unprocessable_entity
    assert json["details"]["items"]["0"].include?("at least 200 g")
    assert_equal 0, Order.count
  end

  test "rejects off-step, zero, negative and non-numeric quantities" do
    [ 225, 0, -200, "abc", nil ].each do |g|
      place([ { product_id: @mushroom.id, grams: g } ])
      assert_response :unprocessable_entity, "grams=#{g.inspect} should be rejected"
    end
  end

  test "rejects empty carts, duplicates, inactive and out of stock products" do
    place([])
    assert_response :unprocessable_entity

    place([ { product_id: @mushroom.id, grams: 200 }, { product_id: @mushroom.id, grams: 200 } ])
    assert_response :unprocessable_entity

    @mushroom.update!(in_stock: false)
    place([ { product_id: @mushroom.id, grams: 200 } ])
    assert_response :unprocessable_entity

    @mushroom.update!(in_stock: true, active: false)
    place([ { product_id: @mushroom.id, grams: 200 } ])
    assert_response :unprocessable_entity
    assert_equal 0, Order.count
  end

  test "validates shipping details and rolls back" do
    place([ { product_id: @mushroom.id, grams: 200 } ], pincode: "12")
    assert_response :unprocessable_entity
    assert_equal 0, Order.count
    assert_equal 0, OrderItem.count
  end

  test "later price changes do not alter existing orders" do
    place([ { product_id: @mushroom.id, grams: 1000 } ])
    number = json["order"]["number"]
    @mushroom.update!(price_per_kg_paise: 99_000)
    get "/api/v1/orders/#{number}", headers: sign_in(@user)
    assert_equal 32_000, json["order"]["total_paise"]
  end

  test "users only see their own orders" do
    order = Order.place!(user: @user, items: [ { product_id: @mushroom.id, grams: 200 } ], shipping: shipping)
    other = create_user
    get "/api/v1/orders/#{order.number}", headers: sign_in(other)
    assert_response :not_found
    get "/api/v1/orders", headers: sign_in(other)
    assert_equal [], json["orders"]
  end

  test "pending orders can be cancelled, delivered ones cannot" do
    order = Order.place!(user: @user, items: [ { product_id: @mushroom.id, grams: 200 } ], shipping: shipping)
    post "/api/v1/orders/#{order.number}/cancel", headers: sign_in(@user)
    assert_response :ok
    assert order.reload.cancelled?

    order.update!(status: :delivered)
    post "/api/v1/orders/#{order.number}/cancel", headers: sign_in(@user)
    assert_response :unprocessable_entity
  end
end
