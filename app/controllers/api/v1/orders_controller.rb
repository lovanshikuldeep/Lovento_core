module Api
  module V1
    class OrdersController < BaseController
      before_action :authenticate!

      # GET /api/v1/orders
      def index
        orders, meta = paginate(current_user.orders.recent.includes(:items))
        render json: { orders: orders.map { |o| ApiSerializer.order(o) }, meta: meta }
      end

      # GET /api/v1/orders/:number
      def show
        render json: { order: ApiSerializer.order(current_user.orders.includes(:items).find_by!(number: params[:number])) }
      end

      # POST /api/v1/orders
      def create
        order = Order.place!(user: current_user, items: item_params, shipping: shipping_params)
        notify_order_placed(order)
        render json: { order: ApiSerializer.order(order) }, status: :created
      rescue Order::InvalidItems => e
        render_error e.message, status: :unprocessable_entity, details: { items: e.errors_by_item }
      end

      # POST /api/v1/orders/:number/cancel
      def cancel
        order = current_user.orders.find_by!(number: params[:number])
        return render_error("This order can no longer be cancelled", status: :unprocessable_entity) unless order.cancellable?
        order.cancelled!
        render json: { order: ApiSerializer.order(order) }
      end

      private

      # The order is already saved at this point, so a mail problem must never turn
      # a successful checkout into an error response.
      def notify_order_placed(order)
        OrderMailer.confirmation(order).deliver_later
      rescue StandardError => e
        Rails.logger.error("Could not queue confirmation email for order #{order.number}: #{e.class}: #{e.message}")
      end

      def shipping_params
        params.expect(order: %i[shipping_name phone address_line city state pincode notes payment_method])
              .to_h.symbolize_keys.tap { |h| h[:payment_method] ||= "cod" }
      end

      def item_params
        raw = params.require(:order).fetch(:items, [])
        raise ActionController::ParameterMissing, :items unless raw.is_a?(Array)
        raw.map do |i|
          { product_id: Integer(i[:product_id], exception: false), grams: Integer(i[:grams], exception: false) }
        end
      end
    end
  end
end
