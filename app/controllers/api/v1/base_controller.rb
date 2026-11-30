module Api
  module V1
    class BaseController < ActionController::API
      include ActionController::HttpAuthentication::Token::ControllerMethods

      rescue_from ActiveRecord::RecordNotFound do
        render_error "Not found", status: :not_found
      end
      rescue_from ActiveRecord::RecordInvalid do |e|
        render_error e.record.errors.full_messages.to_sentence, status: :unprocessable_entity, details: e.record.errors.to_hash
      end
      rescue_from ActionController::ParameterMissing do |e|
        render_error "Missing parameter: #{e.param}", status: :bad_request
      end

      private

      def current_session
        return @current_session if defined?(@current_session)
        token, _ = ActionController::HttpAuthentication::Token.token_and_options(request)
        token ||= request.authorization.to_s[/\ABearer\s+(.+)\z/i, 1]
        @current_session = Session.authenticate(token)&.tap(&:touch_usage!)
      end

      def current_user = current_session&.user

      def authenticate!
        render_error "Please sign in to continue", status: :unauthorized unless current_user
      end

      def require_admin!
        return render_error("Please sign in to continue", status: :unauthorized) unless current_user
        render_error "You do not have permission to do that", status: :forbidden unless current_user.admin?
      end

      def render_error(message, status:, details: nil)
        render json: { error: message, details: details }.compact, status: status
      end

      # Where browsers can reach this API (used to build absolute image URLs).
      def public_base_url = ENV.fetch("PUBLIC_API_URL") { request.base_url }

      def paginate(scope, default_per: 20)
        per = params.fetch(:per, default_per).to_i.clamp(1, 100)
        page = [ params.fetch(:page, 1).to_i, 1 ].max
        total = scope.count
        records = scope.offset((page - 1) * per).limit(per)
        [ records, { page: page, per: per, total: total, total_pages: (total / per.to_f).ceil } ]
      end

      def serialize_product(product) = ApiSerializer.product(product, base_url: public_base_url)
    end
  end
end
