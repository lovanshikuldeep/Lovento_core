class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true
      t.string :number, null: false
      t.integer :status, null: false, default: 0
      t.integer :total_paise, null: false, default: 0
      t.string :payment_method, null: false, default: "cod"
      t.string :shipping_name, null: false
      t.string :phone, null: false
      t.string :address_line, null: false
      t.string :city, null: false
      t.string :state, null: false
      t.string :pincode, null: false
      t.text :notes

      t.timestamps
    end
    add_index :orders, :number, unique: true
    add_index :orders, :status
    add_index :orders, :created_at
  end
end
