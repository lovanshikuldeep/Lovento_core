# Preview at http://localhost:3000/rails/mailers/order_mailer
#
# Uses unsaved sample records, so it works on an empty database and never writes data.
class OrderMailerPreview < ActionMailer::Preview
  # http://localhost:3000/rails/mailers/order_mailer/confirmation
  def confirmation
    OrderMailer.confirmation(sample_order)
  end

  # http://localhost:3000/rails/mailers/order_mailer/confirmation_with_notes
  def confirmation_with_notes
    OrderMailer.confirmation(sample_order(notes: "Please call before delivery.\nGate code is 4821."))
  end

  private

  def sample_order(**overrides)
    user = User.new(name: "Asha Patil", email: "asha@example.com")
    order = Order.new({
      number: "LV-261205-AB12C",
      user: user,
      created_at: Time.current,
      payment_method: "cod",
      shipping_name: "Asha Patil",
      phone: "9876543210",
      address_line: "12 Farm Road, Baner",
      city: "Pune",
      state: "Maharashtra",
      pincode: "411045"
    }.merge(overrides))

    order.items.build(product_name: "Fresh Mushrooms", price_per_kg_paise: 32_000, grams: 500, line_total_paise: 16_000)
    order.items.build(product_name: "Frozen Green Peas", price_per_kg_paise: 16_000, grams: 1_500, line_total_paise: 24_000)
    order.total_paise = order.items.sum(&:line_total_paise)
    order
  end
end
