class OrderItem < ApplicationRecord
  belongs_to :order
  belongs_to :product

  validates :product_name, presence: true
  validates :grams, numericality: { only_integer: true, greater_than: 0 }
  validates :price_per_kg_paise, :line_total_paise, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
end
