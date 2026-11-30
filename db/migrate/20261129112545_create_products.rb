class CreateProducts < ActiveRecord::Migration[8.1]
  def change
    create_table :products do |t|
      t.string :name, null: false
      t.string :slug, null: false
      t.string :tagline
      t.text :description
      t.integer :price_per_kg_paise, null: false # rate per 1 kg, in paise (1 INR = 100 paise)
      t.integer :min_order_grams, null: false, default: 200
      t.integer :step_grams, null: false, default: 50
      t.boolean :active, null: false, default: true
      t.boolean :in_stock, null: false, default: true
      t.integer :position, null: false, default: 0

      t.timestamps
    end
    add_index :products, :slug, unique: true
    add_index :products, [ :active, :position ]
    add_check_constraint :products, "price_per_kg_paise >= 0", name: "products_price_non_negative"
    add_check_constraint :products, "min_order_grams > 0 AND step_grams > 0", name: "products_grams_positive"
  end
end
