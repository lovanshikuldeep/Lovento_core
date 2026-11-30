# Idempotent: safe to run repeatedly (`bin/rails db:seed`).
#
# Admin credentials come from ENV in any non-development environment.
admin_email    = ENV.fetch("ADMIN_EMAIL", "admin@lovento.local")
admin_password = ENV["ADMIN_PASSWORD"] || (Rails.env.production? ? abort("Set ADMIN_PASSWORD to seed the admin user") : "ChangeMe123!")

admin = User.find_or_initialize_by(email: admin_email)
if admin.new_record?
  admin.assign_attributes(name: "Lovento Admin", password: admin_password, role: :admin)
  admin.save!
  puts "Created admin #{admin.email}"
end

# Placeholder rates: the admin dashboard is where the real rates are set.
[
  {
    name: "Fresh Mushrooms",
    slug: "mushroom",
    tagline: "Farm-fresh button mushrooms, harvested to order",
    description: "Hand-picked from our own farm and packed the same day. Firm, white caps with a mild, earthy flavour - " \
                 "perfect for curries, stir-fries, soups and pizzas. Store refrigerated and use within 4-5 days.",
    price_per_kg_paise: 32_000,
    position: 1
  },
  {
    name: "Frozen Green Peas",
    slug: "green-peas",
    tagline: "Sweet green peas, frozen at peak freshness",
    description: "Shelled and flash-frozen within hours of harvest to lock in colour, sweetness and nutrition. " \
                 "No preservatives. Cook straight from the freezer - great for pulao, curries, samosas and snacks.",
    price_per_kg_paise: 16_000,
    position: 2
  }
].each do |attrs|
  product = Product.find_or_initialize_by(slug: attrs[:slug])
  product.assign_attributes(attrs) if product.new_record? # never overwrite rates an admin has edited
  product.save! if product.new_record? || product.changed?
end

puts "Seeded #{Product.count} products, #{User.count} users"
