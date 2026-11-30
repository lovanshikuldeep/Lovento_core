module Api
  module V1
    class AuthController < BaseController
      rate_limit to: 10, within: 3.minutes, only: %i[login register],
                 with: -> { render_error "Too many attempts. Please try again in a few minutes.", status: :too_many_requests }
      before_action :authenticate!, only: %i[logout me update_me]

      # POST /api/v1/auth/register
      def register
        user = User.create!(params.expect(user: %i[name email password phone]).merge(role: :user))
        render_session(user, status: :created)
      end

      # POST /api/v1/auth/login
      def login
        user = User.find_by(email: params[:email].to_s.strip.downcase)
        if user&.authenticate(params[:password].to_s)
          render_session(user)
        else
          render_error "Invalid email or password", status: :unauthorized
        end
      end

      # DELETE /api/v1/auth/logout
      def logout
        current_session.destroy
        head :no_content
      end

      # GET /api/v1/auth/me
      def me = render(json: { user: ApiSerializer.user(current_user) })

      # PATCH /api/v1/auth/me
      def update_me
        attrs = params.expect(user: %i[name phone password current_password])
        if attrs[:password].present?
          unless current_user.authenticate(attrs[:current_password].to_s)
            return render_error "Current password is incorrect", status: :unprocessable_entity
          end
        end
        current_user.update!(attrs.except(:current_password).compact_blank)
        render json: { user: ApiSerializer.user(current_user) }
      end

      private

      def render_session(user, status: :ok)
        session = Session.start!(user, user_agent: request.user_agent)
        render json: { token: session.token, expires_at: session.expires_at, user: ApiSerializer.user(user) }, status: status
      end
    end
  end
end
