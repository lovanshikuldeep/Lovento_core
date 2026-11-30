module Api
  module V1
    class ProductsController < BaseController
      # GET /api/v1/products
      def index
        render json: { products: Product.active.ordered.with_attached_image.map { |p| serialize_product(p) } }
      end

      # GET /api/v1/products/:slug
      def show
        render json: { product: serialize_product(Product.active.find_by!(slug: params[:slug])) }
      end
    end
  end
end
