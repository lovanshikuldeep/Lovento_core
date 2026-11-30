require "test_helper"

class ProductTest < ActiveSupport::TestCase
  test "slug is generated from name" do
    assert_equal "frozen-green-peas", create_product(name: "Frozen Green Peas").slug
  end

  test "default minimum order is 200 grams" do
    assert_equal 200, create_product.min_order_grams
  end

  test "valid_quantity? enforces minimum and step" do
    p = create_product(min_order_grams: 200, step_grams: 50)
    assert p.valid_quantity?(200)
    assert p.valid_quantity?(250)
    assert p.valid_quantity?(1000)
    assert_not p.valid_quantity?(150)
    assert_not p.valid_quantity?(225)
    assert_not p.valid_quantity?(nil)
    assert_not p.valid_quantity?("300")
  end

  test "price_for prorates the per-kg rate" do
    p = create_product(price_per_kg_paise: 32_000)
    assert_equal 6_400, p.price_for(200)
    assert_equal 32_000, p.price_for(1000)
    assert_equal 8_000, p.price_for(250)
  end

  test "negative price is rejected" do
    assert_not Product.new(name: "x", price_per_kg_paise: -1).valid?
  end
end
