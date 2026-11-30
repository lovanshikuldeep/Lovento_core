require "test_helper"

class ProductsTest < ActionDispatch::IntegrationTest
  test "public listing shows only active products in order" do
    b = create_product(name: "B", position: 2)
    a = create_product(name: "A", position: 1)
    create_product(name: "Hidden", active: false)

    get "/api/v1/products"
    assert_response :ok
    assert_equal [ a.slug, b.slug ], json["products"].map { |p| p["slug"] }
  end

  test "show by slug, 404 for inactive" do
    p = create_product(name: "Fresh Mushroom")
    get "/api/v1/products/#{p.slug}"
    assert_response :ok
    assert_equal 200, json["product"]["min_order_grams"]

    p.update!(active: false)
    get "/api/v1/products/#{p.slug}"
    assert_response :not_found
  end
end
