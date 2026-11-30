# Plain-hash JSON representations shared by all API controllers.
module ApiSerializer
  module_function

  def user(u)
    { id: u.id, name: u.name, email: u.email, phone: u.phone, role: u.role, created_at: u.created_at }
  end
end
