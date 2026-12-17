module OrderMailerHelper
  # Customers are in India; emails show local time regardless of the app's (UTC) time zone.
  DISPLAY_TIME_ZONE = "Asia/Kolkata".freeze

  PAYMENT_LABELS = { "cod" => "Cash on delivery" }.freeze

  # 32_000 -> "₹320.00"
  def format_rupees(paise)
    number_to_currency(paise.to_i / 100.0, unit: "₹", precision: 2)
  end

  # 200 -> "200 g", 1500 -> "1.5 kg"
  def format_weight(grams)
    return "#{grams} g" if grams.to_i < 1000

    "#{number_with_precision(grams.to_i / 1000.0, precision: 2, strip_insignificant_zeros: true)} kg"
  end

  def format_placed_at(time)
    time.in_time_zone(DISPLAY_TIME_ZONE).strftime("%-d %b %Y, %-l:%M %p %Z")
  end

  def payment_method_label(method)
    PAYMENT_LABELS.fetch(method.to_s) { method.to_s.humanize }
  end
end
