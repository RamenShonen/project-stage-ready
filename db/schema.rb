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

ActiveRecord::Schema[8.1].define(version: 2026_12_07_064638) do
  # These are extensions that must be enabled in order to support this database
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
  add_foreign_key "memberships", "organizations"
  add_foreign_key "memberships", "users"
  add_foreign_key "production_assignments", "memberships"
  add_foreign_key "production_assignments", "productions"
  add_foreign_key "productions", "organizations"
end
