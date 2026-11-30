module Api
  module V1
    module Admin
      class OrdersController < BaseController
        # GET /api/v1/admin/orders?status=pending&page=1
        def index
          scope = Order.recent.includes(:items, :user)
          scope = scope.where(status: params[:status]) if Order.statuses.key?(params[:status])
          orders, meta = paginate(scope)
          render json: { orders: orders.map { |o| ApiSerializer.order(o, include_user: true) }, meta: meta }
        end

        def show
          render json: { order: ApiSerializer.order(Order.includes(:items, :user).find_by!(number: params[:number]), include_user: true) }
        end

        # PATCH /api/v1/admin/orders/:number  { status: "confirmed" }
        def update
          order = Order.includes(:items, :user).find_by!(number: params[:number])
          status = params.expect(order: [ :status ])[:status]
          return render_error("Unknown status", status: :unprocessable_entity) unless Order.statuses.key?(status)
          order.update!(status: status)
          render json: { order: ApiSerializer.order(order, include_user: true) }
        end
      end
    end
  end
end
