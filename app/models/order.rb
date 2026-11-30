class Order < ApplicationRecord
  class InvalidItems < StandardError
    attr_reader :errors_by_item
    def initialize(errors_by_item)
      @errors_by_item = errors_by_item
      super("Some items in your order are invalid")
    end
  end

  belongs_to :user
  has_many :items, class_name: "OrderItem", dependent: :destroy

  enum :status, {
    pending: 0, confirmed: 1, out_for_delivery: 2, delivered: 3, cancelled: 4
  }, default: :pending

  PAYMENT_METHODS = %w[cod].freeze # online payments arrive in a later version

  normalizes :shipping_name, :address_line, :city, :state, :pincode, :phone, with: ->(v) { v.to_s.strip }

  validates :number, presence: true, uniqueness: true
  validates :shipping_name, :address_line, :city, :state, presence: true, length: { maximum: 200 }
  validates :phone, presence: true, format: { with: /\A[0-9+\-\s]{7,15}\z/ }
  validates :pincode, presence: true, format: { with: /\A\d{6}\z/, message: "must be a 6 digit PIN code" }
  validates :payment_method, inclusion: { in: PAYMENT_METHODS }
  validates :notes, length: { maximum: 1000 }

  scope :recent, -> { order(created_at: :desc, id: :desc) }

  before_validation :assign_number, on: :create

  # Builds an order from [{ product_id:, grams: }, ...]. Prices are always taken from
  # the database, never from the client.
  def self.place!(user:, items:, shipping:)
    order = new(shipping.merge(user: user))
    errors_by_item = {}
    seen = Set.new

    raise InvalidItems.new({ base: "Your cart is empty" }) if items.blank?

    transaction do
      products = Product.where(id: items.map { |i| i[:product_id] }).index_by(&:id)

      items.each_with_index do |item, idx|
        product = products[item[:product_id]]
        grams = item[:grams]

        if product.nil? || !product.purchasable?
          errors_by_item[idx] = "#{product&.name || 'This product'} is not available right now"
        elsif !seen.add?(product.id)
          errors_by_item[idx] = "#{product.name} appears more than once"
        elsif !product.valid_quantity?(grams)
          errors_by_item[idx] = "#{product.name} must be at least #{product.min_order_grams} g, in steps of #{product.step_grams} g"
        else
          order.items.build(
            product: product,
            product_name: product.name,
            price_per_kg_paise: product.price_per_kg_paise,
            grams: grams,
            line_total_paise: product.price_for(grams)
          )
        end
      end

      raise InvalidItems.new(errors_by_item) if errors_by_item.any?

      order.total_paise = order.items.sum(&:line_total_paise)
      order.save!
    end

    order
  end

  def cancellable? = pending? || confirmed?

  private

  def assign_number
    return if number.present?
    loop do
      self.number = "LV-#{Time.current.strftime('%y%m%d')}-#{SecureRandom.alphanumeric(5).upcase}"
      break unless Order.exists?(number: number)
    end
  end
end
