module Api
  module V1
    module Admin
      class UsersController < BaseController
        # GET /api/v1/admin/users
        def index
          users, meta = paginate(User.order(created_at: :desc))
          render json: { users: users.map { |u| ApiSerializer.user(u) }, meta: meta }
        end

        # PATCH /api/v1/admin/users/:id  { user: { role: "admin" } }
        def update
          user = User.find(params[:id])
          role = params.expect(user: [ :role ])[:role]
          return render_error("Unknown role", status: :unprocessable_entity) unless User.roles.key?(role)
          if user == current_user
            return render_error("You cannot change your own role", status: :unprocessable_entity)
          end
          user.update!(role: role)
          render json: { user: ApiSerializer.user(user) }
        end
      end
    end
  end
end
