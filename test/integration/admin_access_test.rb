require "test_helper"

class AdminAccessTest < ActionDispatch::IntegrationTest
  setup do
    @admin = create_user(role: :admin)
    @user = create_user
    @product = create_product(name: "Mushroom", price_per_kg_paise: 30_000)
  end

  test "anonymous and regular users cannot reach admin endpoints" do
    get "/api/v1/admin/products"
    assert_response :unauthorized

    get "/api/v1/admin/products", headers: sign_in(@user)
    assert_response :forbidden

    patch "/api/v1/admin/products/#{@product.id}", params: { product: { price_per_kg_paise: 1 } }, as: :json, headers: sign_in(@user)
    assert_response :forbidden
    assert_equal 30_000, @product.reload.price_per_kg_paise
  end

  test "admin can update rate and details" do
    patch "/api/v1/admin/products/#{@product.id}",
          params: { product: { price_per_kg_paise: 35_000, in_stock: false, description: "New" } }, as: :json,
          headers: sign_in(@admin)
    assert_response :ok
    assert_equal 35_000, @product.reload.price_per_kg_paise
    assert_not @product.in_stock
  end

  test "admin can upload an image and it is exposed as a URL" do
    file = fixture_file_upload(Rails.root.join("test/fixtures/files/pixel.png"), "image/png")
    patch "/api/v1/admin/products/#{@product.id}", params: { product: { image: file } }, headers: sign_in(@admin)
    assert_response :ok
    assert json["product"]["image_url"].start_with?("http")
    assert @product.reload.image.attached?
  end

  test "non-image uploads are rejected" do
    file = fixture_file_upload(Rails.root.join("test/fixtures/files/notes.txt"), "text/plain")
    patch "/api/v1/admin/products/#{@product.id}", params: { product: { image: file } }, headers: sign_in(@admin)
    assert_response :unprocessable_entity
  end

  test "admin can create products and manage order status" do
    post "/api/v1/admin/products", params: { product: { name: "Oyster Mushroom", price_per_kg_paise: 40_000 } }, as: :json, headers: sign_in(@admin)
    assert_response :created
    assert_equal "oyster-mushroom", json["product"]["slug"]

    order = Order.place!(user: @user, items: [ { product_id: @product.id, grams: 200 } ], shipping: shipping)
    patch "/api/v1/admin/orders/#{order.number}", params: { order: { status: "confirmed" } }, as: :json, headers: sign_in(@admin)
    assert_response :ok
    assert order.reload.confirmed?

    patch "/api/v1/admin/orders/#{order.number}", params: { order: { status: "bogus" } }, as: :json, headers: sign_in(@admin)
    assert_response :unprocessable_entity
  end

  test "admin cannot change their own role but can promote others" do
    patch "/api/v1/admin/users/#{@admin.id}", params: { user: { role: "user" } }, as: :json, headers: sign_in(@admin)
    assert_response :unprocessable_entity
    assert @admin.reload.admin?

    patch "/api/v1/admin/users/#{@user.id}", params: { user: { role: "admin" } }, as: :json, headers: sign_in(@admin)
    assert_response :ok
    assert @user.reload.admin?
  end
end
