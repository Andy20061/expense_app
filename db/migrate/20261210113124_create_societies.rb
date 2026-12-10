class CreateSocieties < ActiveRecord::Migration[8.1]
 def change
    create_table :societies do |t|
      t.string  :name, null: false
      t.decimal :budget, precision: 12, scale: 2, null: false, default: 0
      t.timestamps
    end
    add_index :societies, :name, unique: true
    add_check_constraint :societies, "budget >= 0", name: "society_budget_non_negative"
  end
end