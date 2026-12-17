require "test_helper"
require_relative "previews/order_mailer_preview"

class OrderMailerTest < ActionMailer::TestCase
  setup do
    @user = create_user(email: "asha@example.com")
    @mushroom = create_product(name: "Fresh Mushrooms", price_per_kg_paise: 32_000)
    @peas = create_product(name: "Green Peas", price_per_kg_paise: 16_000)
    @order = Order.place!(
      user: @user,
      items: [ { product_id: @mushroom.id, grams: 500 }, { product_id: @peas.id, grams: 1500 } ],
      shipping: { shipping_name: "Asha", phone: "9876543210", address_line: "12 Farm Road", city: "Pune",
                  state: "Maharashtra", pincode: "411001", notes: "Call <b>first</b>" }
    )
  end

  test "confirmation is addressed to the customer with the order number in the subject" do
    mail = OrderMailer.confirmation(@order)

    assert_equal [ "asha@example.com" ], mail.to
    assert_equal "We've received your order #{@order.number}", mail.subject
    assert_equal [ "no-reply@lovento.local" ], mail.from
  end

  test "confirmation has html and text parts listing items, total and delivery details" do
    mail = OrderMailer.confirmation(@order)

    assert_equal 2, mail.parts.size
    [ mail.html_part.body.to_s, mail.text_part.body.to_s ].each do |body|
      assert_includes body, @order.number
      assert_includes body, "Fresh Mushrooms"
      assert_includes body, "500 g"
      assert_includes body, "1.5 kg"
      assert_includes body, "₹160.00" # 500 g of mushrooms
      assert_includes body, "₹240.00" # 1.5 kg of peas
      assert_includes body, "₹400.00" # total
      assert_includes body, "Cash on delivery"
      assert_includes body, "12 Farm Road"
      assert_includes body, "Pune, Maharashtra 411001"
    end
  end

  test "customer supplied text is escaped in the html part" do
    mail = OrderMailer.confirmation(@order)

    assert_includes mail.html_part.body.to_s, "Call &lt;b&gt;first&lt;/b&gt;"
    assert_not_includes mail.html_part.body.to_s, "<b>first</b>"
  end

  test "notes section is omitted when there are no notes" do
    @order.update!(notes: nil)
    mail = OrderMailer.confirmation(@order)

    assert_not_includes mail.text_part.body.to_s, "YOUR NOTES"
    assert_not_includes mail.html_part.body.to_s, "Your notes"
  end

  test "sender can be configured with MAIL_FROM" do
    ENV["MAIL_FROM"] = "Lovento Orders <orders@lovento.test>"
    assert_equal [ "orders@lovento.test" ], OrderMailer.confirmation(@order).from
  ensure
    ENV.delete("MAIL_FROM")
  end

  test "all previews render" do
    %w[confirmation confirmation_with_notes].each do |name|
      mail = OrderMailerPreview.call(name)
      assert_equal [ "asha@example.com" ], mail.to, "#{name} preview should render"
      assert_includes mail.text_part.body.to_s, "LV-261205-AB12C"
      assert_includes mail.text_part.body.to_s, "₹400.00"
    end
  end
end
