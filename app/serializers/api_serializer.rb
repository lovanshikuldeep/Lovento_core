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

  def image_url(product, base_url)
    return nil unless product.image.attached?
    path = Rails.application.routes.url_helpers.rails_storage_proxy_path(product.image, only_path: true)
    "#{base_url}#{path}"
  end
end
