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

ActiveRecord::Schema[7.1].define(version: 2026_12_21_095502) do
  create_table "booking_items", force: :cascade do |t|
    t.integer "booking_id", null: false
    t.integer "ticket_type_id", null: false
    t.integer "quantity"
    t.decimal "price"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["booking_id"], name: "index_booking_items_on_booking_id"
    t.index ["ticket_type_id"], name: "index_booking_items_on_ticket_type_id"
  end

  create_table "bookings", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "event_id", null: false
    t.string "booking_reference"
    t.decimal "subtotal"
    t.decimal "discount_amount"
    t.decimal "total_amount"
    t.integer "status"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "discount_code_id"
    t.index ["booking_reference"], name: "index_bookings_on_booking_reference", unique: true
    t.index ["discount_code_id"], name: "index_bookings_on_discount_code_id"
    t.index ["event_id"], name: "index_bookings_on_event_id"
    t.index ["user_id"], name: "index_bookings_on_user_id"
  end

  create_table "categories", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "discount_codes", force: :cascade do |t|
    t.integer "event_id", null: false
    t.string "code", null: false
    t.integer "discount_percentage", null: false
    t.integer "max_uses", null: false
    t.integer "used_count", default: 0, null: false
    t.datetime "expires_at", null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["event_id", "code"], name: "index_discount_codes_on_event_id_and_code", unique: true
    t.index ["event_id"], name: "index_discount_codes_on_event_id"
  end

  create_table "events", force: :cascade do |t|
    t.string "title", null: false
    t.text "description"
    t.string "venue", null: false
    t.string "city", null: false
    t.datetime "start_time", null: false
    t.datetime "end_time", null: false
    t.integer "status", default: 0, null: false
    t.integer "user_id", null: false
    t.integer "category_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["category_id"], name: "index_events_on_category_id"
    t.index ["user_id"], name: "index_events_on_user_id"
  end

  create_table "ticket_types", force: :cascade do |t|
    t.integer "event_id", null: false
    t.string "name"
    t.decimal "price"
    t.integer "total_seats"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "lock_version", default: 0, null: false
    t.index ["event_id"], name: "index_ticket_types_on_event_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "full_name"
    t.string "phone_number"
    t.integer "role", default: 0, null: false
    t.integer "account_status", default: 0, null: false
    t.integer "organiser_approval_status", default: 0, null: false
    t.text "rejection_reason"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "booking_items", "bookings"
  add_foreign_key "booking_items", "ticket_types"
  add_foreign_key "bookings", "discount_codes"
  add_foreign_key "bookings", "events"
  add_foreign_key "bookings", "users"
  add_foreign_key "discount_codes", "events"
  add_foreign_key "events", "categories"
  add_foreign_key "events", "users"
  add_foreign_key "ticket_types", "events"
end
