# Plain-hash JSON representations shared by all API controllers.
module ApiSerializer
  module_function

  def user(u)
    { id: u.id, name: u.name, email: u.email, phone: u.phone, role: u.role, created_at: u.created_at }
  end

  def product(p, base_url:)
    {
      id: p.id,
      name: p.name,
      slug: p.slug,
      tagline: p.tagline,
      description: p.description,
      price_per_kg_paise: p.price_per_kg_paise,
      min_order_grams: p.min_order_grams,
      step_grams: p.step_grams,
      active: p.active,
      in_stock: p.in_stock,
      position: p.position,
      image_url: image_url(p, base_url),
      updated_at: p.updated_at
    }
  end

  def order_item(i)
    {
      id: i.id, product_id: i.product_id, product_name: i.product_name,
      price_per_kg_paise: i.price_per_kg_paise, grams: i.grams, line_total_paise: i.line_total_paise
    }
  end

  def order(o, include_user: false)
    data = {
      id: o.id, number: o.number, status: o.status, total_paise: o.total_paise,
      payment_method: o.payment_method,
      shipping_name: o.shipping_name, phone: o.phone, address_line: o.address_line,
      city: o.city, state: o.state, pincode: o.pincode, notes: o.notes,
      created_at: o.created_at, updated_at: o.updated_at,
      items: o.items.map { |i| order_item(i) }
    }
    data[:user] = { id: o.user.id, name: o.user.name, email: o.user.email } if include_user
    data
  end

  def image_url(product, base_url)
    return nil unless product.image.attached?
    path = Rails.application.routes.url_helpers.rails_storage_proxy_path(product.image, only_path: true)
    "#{base_url}#{path}"
  end
end
