class CreateOrderItems < ActiveRecord::Migration[8.1]
  def change
    create_table :order_items do |t|
      t.references :order, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      # Snapshot of the product at purchase time so later price edits don't rewrite history.
      t.string :product_name, null: false
      t.integer :price_per_kg_paise, null: false
      t.integer :grams, null: false
      t.integer :line_total_paise, null: false

      t.timestamps
    end
    add_check_constraint :order_items, "grams > 0", name: "order_items_grams_positive"
  end
end
