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

ActiveRecord::Schema[8.1].define(version: 2026_12_08_031113) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "btree_gist"
  enable_extension "pg_catalog.plpgsql"

  create_table "checklist_tasks", force: :cascade do |t|
    t.bigint "production_id", null: false
    t.bigint "production_assignment_id", null: false
    t.string "title", null: false
    t.string "department", null: false
    t.date "due_date"
    t.boolean "required", default: true, null: false
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["production_assignment_id"], name: "index_checklist_tasks_on_production_assignment_id"
    t.index ["production_id"], name: "index_checklist_tasks_on_production_id"
  end

  create_table "equipment_items", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.string "name", null: false
    t.string "condition", default: "operational", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["organization_id", "name"], name: "index_equipment_items_on_organization_id_and_name", unique: true
    t.check_constraint "condition::text = ANY (ARRAY['operational'::character varying, 'broken'::character varying, 'under_repair'::character varying, 'retired'::character varying]::text[])", name: "equipment_items_valid_condition"
  end

  create_table "equipment_reservations", force: :cascade do |t|
    t.bigint "production_id", null: false
    t.bigint "equipment_item_id", null: false
    t.datetime "starts_at", null: false
    t.datetime "ends_at", null: false
    t.datetime "cancelled_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "required", default: true, null: false
    t.index ["equipment_item_id"], name: "index_equipment_reservations_on_equipment_item_id"
    t.index ["production_id"], name: "index_equipment_reservations_on_production_id"
    t.check_constraint "starts_at < ends_at", name: "equipment_reservations_valid_interval"
    t.exclusion_constraint "equipment_item_id WITH =, tsrange(starts_at, ends_at, '[)'::text) WITH &&", where: "cancelled_at IS NULL", using: :gist, name: "equipment_reservations_no_overlap"
  end

  create_table "external_rentals", force: :cascade do |t|
    t.bigint "production_id", null: false
    t.string "vendor_name", null: false
    t.string "item_name", null: false
    t.integer "quantity", default: 1, null: false
    t.string "booking_reference"
    t.boolean "required", default: true, null: false
    t.string "status", default: "requested", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["production_id"], name: "index_external_rentals_on_production_id"
    t.check_constraint "quantity > 0", name: "external_rentals_positive_quantity"
    t.check_constraint "status::text = ANY (ARRAY['requested'::character varying, 'confirmed'::character varying, 'received'::character varying, 'returned'::character varying, 'cancelled'::character varying]::text[])", name: "external_rentals_valid_status"
  end

  create_table "memberships", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "organization_id", null: false
    t.string "role", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["organization_id"], name: "index_memberships_on_organization_id"
    t.index ["user_id", "organization_id"], name: "index_memberships_on_user_id_and_organization_id", unique: true
    t.check_constraint "role::text = ANY (ARRAY['production_manager'::character varying, 'crew_member'::character varying]::text[])", name: "memberships_valid_role"
  end

  create_table "organizations", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "production_approvals", force: :cascade do |t|
    t.bigint "production_id", null: false
    t.bigint "approved_by_id", null: false
    t.string "readiness_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["approved_by_id"], name: "index_production_approvals_on_approved_by_id"
    t.index ["production_id", "id"], name: "index_production_approvals_on_production_id_and_id"
  end

  create_table "production_assignments", force: :cascade do |t|
    t.bigint "membership_id", null: false
    t.bigint "production_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "display_name"
    t.string "department"
    t.string "position"
    t.index ["membership_id", "production_id"], name: "idx_on_membership_id_production_id_eceda33e83", unique: true
    t.index ["production_id"], name: "index_production_assignments_on_production_id"
  end

  create_table "production_issues", force: :cascade do |t|
    t.bigint "production_id", null: false
    t.bigint "reported_by_id", null: false
    t.bigint "resolved_by_id"
    t.string "title", null: false
    t.string "department", null: false
    t.string "severity", default: "normal", null: false
    t.text "description"
    t.text "resolution_note"
    t.datetime "resolved_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["production_id"], name: "index_production_issues_on_production_id"
    t.index ["reported_by_id"], name: "index_production_issues_on_reported_by_id"
    t.index ["resolved_by_id"], name: "index_production_issues_on_resolved_by_id"
    t.check_constraint "resolved_at IS NULL AND resolved_by_id IS NULL AND resolution_note IS NULL OR resolved_at IS NOT NULL AND resolved_by_id IS NOT NULL AND resolution_note IS NOT NULL", name: "production_issues_resolution_details"
    t.check_constraint "severity::text = ANY (ARRAY['normal'::character varying, 'critical'::character varying]::text[])", name: "production_issues_valid_severity"
  end

  create_table "productions", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.string "name", null: false
    t.string "venue", null: false
    t.date "show_date", null: false
    t.datetime "crew_call_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["organization_id"], name: "index_productions_on_organization_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "checklist_tasks", "production_assignments"
  add_foreign_key "checklist_tasks", "productions"
  add_foreign_key "equipment_items", "organizations"
  add_foreign_key "equipment_reservations", "equipment_items"
  add_foreign_key "equipment_reservations", "productions"
  add_foreign_key "external_rentals", "productions"
  add_foreign_key "memberships", "organizations"
  add_foreign_key "memberships", "users"
  add_foreign_key "production_approvals", "productions"
  add_foreign_key "production_approvals", "users", column: "approved_by_id"
  add_foreign_key "production_assignments", "memberships"
  add_foreign_key "production_assignments", "productions"
  add_foreign_key "production_issues", "productions"
  add_foreign_key "production_issues", "users", column: "reported_by_id"
  add_foreign_key "production_issues", "users", column: "resolved_by_id"
  add_foreign_key "productions", "organizations"
end
