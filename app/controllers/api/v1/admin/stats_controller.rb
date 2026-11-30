module Api
  module V1
    module Admin
      class StatsController < BaseController
        # GET /api/v1/admin/stats
        def show
          counted = Order.where.not(status: :cancelled)
          render json: {
            stats: {
              orders_total: Order.count,
              orders_pending: Order.pending.count,
              revenue_paise: counted.sum(:total_paise),
              users_total: User.user.count,
              products_active: Product.active.count
            }
          }
        end
      end
    end
  end
end
