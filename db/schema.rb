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

ActiveRecord::Schema[8.1].define(version: 2026_12_02_200525) do
  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "booking_services", force: :cascade do |t|
    t.integer "booking_id", null: false
    t.integer "service_id", null: false
    t.integer "quantity", default: 1, null: false
    t.decimal "price", precision: 10, scale: 2, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["booking_id", "service_id"], name: "index_booking_services_on_booking_id_and_service_id", unique: true
    t.index ["booking_id"], name: "index_booking_services_on_booking_id"
    t.index ["service_id"], name: "index_booking_services_on_service_id"
  end

  create_table "booking_status_changes", force: :cascade do |t|
    t.integer "booking_id", null: false
    t.integer "user_id"
    t.string "from_status"
    t.string "to_status", null: false
    t.datetime "created_at", null: false
    t.index ["booking_id"], name: "index_booking_status_changes_on_booking_id"
    t.index ["user_id"], name: "index_booking_status_changes_on_user_id"
  end

  create_table "bookings", force: :cascade do |t|
    t.integer "house_id", null: false
    t.integer "user_id"
    t.string "guest_name", null: false
    t.string "phone", null: false
    t.string "email"
    t.date "check_in", null: false
    t.date "check_out", null: false
    t.integer "guests", default: 1, null: false
    t.string "status", default: "Заявка", null: false
    t.string "source", default: "Сайт", null: false
    t.decimal "total", precision: 10, scale: 2, default: "0.0", null: false
    t.text "comment"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "arrival", default: "Самостійно", null: false
    t.decimal "arrival_cost", precision: 10, scale: 2, default: "0.0", null: false
    t.string "arrival_time"
    t.string "payment_method", default: "На місці", null: false
    t.index ["house_id", "check_in"], name: "index_bookings_on_house_id_and_check_in"
    t.index ["house_id"], name: "index_bookings_on_house_id"
    t.index ["user_id"], name: "index_bookings_on_user_id"
  end

  create_table "contact_messages", force: :cascade do |t|
    t.integer "user_id"
    t.string "name", null: false
    t.string "email", null: false
    t.string "phone"
    t.string "subject", null: false
    t.text "body", null: false
    t.string "status", default: "Нове", null: false
    t.text "reply"
    t.datetime "replied_at"
    t.integer "replied_by_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["replied_by_id"], name: "index_contact_messages_on_replied_by_id"
    t.index ["user_id"], name: "index_contact_messages_on_user_id"
  end

  create_table "houses", force: :cascade do |t|
    t.string "name", null: false
    t.string "short", null: false
    t.text "description"
    t.integer "capacity", null: false
    t.decimal "price_per_night", precision: 10, scale: 2, null: false
    t.string "theme", default: "#2E5E4E", null: false
    t.string "ical_token", null: false
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "bedrooms", default: 1, null: false
    t.integer "area"
    t.text "amenities"
    t.boolean "published", default: true, null: false
    t.index ["ical_token"], name: "index_houses_on_ical_token", unique: true
  end

  create_table "payments", force: :cascade do |t|
    t.integer "booking_id", null: false
    t.decimal "amount", precision: 10, scale: 2, null: false
    t.date "paid_on", null: false
    t.string "kind", default: "Передоплата", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "pay_method", default: "Готівка", null: false
    t.string "card_last4"
    t.index ["booking_id"], name: "index_payments_on_booking_id"
  end

  create_table "reviews", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "house_id", null: false
    t.integer "booking_id", null: false
    t.integer "rating", null: false
    t.text "body", null: false
    t.string "status", default: "На модерації", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["booking_id"], name: "index_reviews_on_booking_id", unique: true
    t.index ["house_id"], name: "index_reviews_on_house_id"
    t.index ["user_id"], name: "index_reviews_on_user_id"
  end

  create_table "services", force: :cascade do |t|
    t.string "name", null: false
    t.text "description"
    t.decimal "price", precision: 10, scale: 2, null: false
    t.string "unit", default: "за раз", null: false
    t.integer "position", default: 0, null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_services_on_name", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.string "name", null: false
    t.string "email", null: false
    t.string "phone", null: false
    t.string "password_digest", null: false
    t.string "role", default: "customer", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "failed_attempts", default: 0, null: false
    t.datetime "locked_until"
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "booking_services", "bookings"
  add_foreign_key "booking_services", "services"
  add_foreign_key "booking_status_changes", "bookings"
  add_foreign_key "booking_status_changes", "users"
  add_foreign_key "bookings", "houses"
  add_foreign_key "bookings", "users"
  add_foreign_key "contact_messages", "users"
  add_foreign_key "contact_messages", "users", column: "replied_by_id"
  add_foreign_key "payments", "bookings"
  add_foreign_key "reviews", "bookings"
  add_foreign_key "reviews", "houses"
  add_foreign_key "reviews", "users"
end
