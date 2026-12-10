# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_10_113137) do
  create_table "claims", force: :cascade do |t|
    t.string "title", null: false
    t.decimal "amount", precision: 12, scale: 2, null: false
    t.string "receipt"
    t.string "status", default: "submitted", null: false
    t.integer "user_id", null: false
    t.integer "society_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["society_id", "status"], name: "index_claims_on_society_id_and_status"
    t.index ["society_id"], name: "index_claims_on_society_id"
    t.index ["user_id"], name: "index_claims_on_user_id"
    t.check_constraint "amount > 0", name: "claim_amount_positive"
    t.check_constraint "status IN ('submitted','approved','rejected','revised')", name: "claim_valid_status"
  end

  create_table "societies", force: :cascade do |t|
    t.string "name", null: false
    t.decimal "budget", precision: 12, scale: 2, default: "0.0", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_societies_on_name", unique: true
    t.check_constraint "budget >= 0", name: "society_budget_non_negative"
  end

  create_table "users", force: :cascade do |t|
    t.string "name", null: false
    t.string "email", null: false
    t.string "password_digest", null: false
    t.string "role", default: "member", null: false
    t.integer "society_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "lower(email)", name: "index_users_on_lower_email", unique: true
    t.index ["society_id"], name: "index_users_on_society_id"
    t.check_constraint "role IN ('member','officer')", name: "user_valid_role"
  end

  add_foreign_key "claims", "societies"
  add_foreign_key "claims", "users"
  add_foreign_key "users", "societies"
end
