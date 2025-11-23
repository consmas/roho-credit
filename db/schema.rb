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

ActiveRecord::Schema[8.0].define(version: 2024_06_20_120000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "audit_logs", force: :cascade do |t|
    t.bigint "merchant_id"
    t.string "record_type"
    t.bigint "record_id"
    t.string "event_type", null: false
    t.jsonb "data", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["merchant_id"], name: "index_audit_logs_on_merchant_id"
    t.index ["record_type", "record_id"], name: "index_audit_logs_on_record_type_and_record_id"
  end

  create_table "financing_applications", force: :cascade do |t|
    t.bigint "merchant_id", null: false
    t.bigint "institution_id", null: false
    t.string "status", default: "pending", null: false
    t.string "external_order_id", null: false
    t.integer "amount_cents", null: false
    t.string "currency", default: "GHS", null: false
    t.string "customer_first_name", null: false
    t.string "customer_last_name", null: false
    t.string "customer_email", null: false
    t.string "customer_phone", null: false
    t.date "customer_date_of_birth"
    t.string "customer_address"
    t.string "customer_city"
    t.string "customer_country"
    t.string "id_number"
    t.string "employment_status"
    t.string "employer_name"
    t.integer "monthly_income_cents"
    t.boolean "consent_given", default: false, null: false
    t.datetime "consented_at"
    t.string "request_ip"
    t.jsonb "metadata", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["institution_id"], name: "index_financing_applications_on_institution_id"
    t.index ["merchant_id", "external_order_id"], name: "idx_on_merchant_id_external_order_id_33f27b0525"
    t.index ["merchant_id"], name: "index_financing_applications_on_merchant_id"
  end

  create_table "institutions", force: :cascade do |t|
    t.string "name", null: false
    t.string "contact_email"
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "merchants", force: :cascade do |t|
    t.string "name", null: false
    t.string "api_key", null: false
    t.string "webhook_signing_secret", null: false
    t.string "webhook_url"
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["api_key"], name: "index_merchants_on_api_key", unique: true
  end

  add_foreign_key "audit_logs", "merchants"
  add_foreign_key "financing_applications", "institutions"
  add_foreign_key "financing_applications", "merchants"
end
