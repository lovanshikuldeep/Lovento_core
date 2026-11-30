module Api
  module V1
    module Admin
      class ProductsController < BaseController
        before_action :set_product, only: %i[show update]

        # GET /api/v1/admin/products  (includes inactive products)
        def index
          render json: { products: Product.ordered.with_attached_image.map { |p| serialize_product(p) } }
        end

        def show = render(json: { product: serialize_product(@product) })

        # POST /api/v1/admin/products
        def create
          product = Product.create!(product_params)
          render json: { product: serialize_product(product) }, status: :created
        end

        # PATCH /api/v1/admin/products/:id  (multipart when changing the image)
        def update
          @product.update!(product_params)
          render json: { product: serialize_product(@product.reload) }
        end

        private

        def set_product = @product = Product.find(params[:id])

        def product_params
          params.expect(product: %i[name slug tagline description price_per_kg_paise min_order_grams
                                    step_grams active in_stock position image])
        end
      end
    end
  end
end
