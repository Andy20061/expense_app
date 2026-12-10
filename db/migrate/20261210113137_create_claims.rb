class CreateClaims < ActiveRecord::Migration[8.1]
   def change
    create_table :claims do |t|
      t.string  :title, null: false
      t.decimal :amount, precision: 12, scale: 2, null: false
      t.string  :receipt
      t.string  :status, null: false, default: "submitted"
      t.references :user, null: false, foreign_key: true
      t.references :society, null: false, foreign_key: true
      t.timestamps
    end
    add_index :claims, [:society_id, :status]
    add_check_constraint :claims, "amount > 0", name: "claim_amount_positive"
    add_check_constraint :claims,
                         "status IN ('submitted','approved','rejected','revised')",
                         name: "claim_valid_status"
  end
end