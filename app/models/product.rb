class Product < ApplicationRecord
  ALLOWED_IMAGE_TYPES = %w[image/jpeg image/png image/webp].freeze
  MAX_IMAGE_SIZE = 5.megabytes

  has_one_attached :image
  has_many :order_items, dependent: :restrict_with_error

  before_validation :generate_slug, if: -> { slug.blank? && name.present? }

  validates :name, presence: true, length: { maximum: 120 }
  validates :slug, presence: true, uniqueness: true, format: { with: /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/ }
  validates :price_per_kg_paise, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :min_order_grams, numericality: { only_integer: true, greater_than: 0 }
  validates :step_grams, numericality: { only_integer: true, greater_than: 0 }
  validate :image_is_acceptable

  scope :active, -> { where(active: true) }
  scope :ordered, -> { order(:position, :id) }

  # Is `grams` a quantity we are willing to sell for this product?
  def valid_quantity?(grams)
    grams.is_a?(Integer) && grams >= min_order_grams && ((grams - min_order_grams) % step_grams).zero?
  end

  def price_for(grams) = ((price_per_kg_paise * grams) + 500) / 1000 # rounded to nearest paisa

  def purchasable? = active? && in_stock?

  private

  def generate_slug = self.slug = name.parameterize

  def image_is_acceptable
    return unless image.attached?
    errors.add(:image, "must be a JPEG, PNG or WebP") unless ALLOWED_IMAGE_TYPES.include?(image.blob.content_type)
    errors.add(:image, "must be smaller than 5 MB") if image.blob.byte_size > MAX_IMAGE_SIZE
  end
end
