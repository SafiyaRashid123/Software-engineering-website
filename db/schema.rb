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

ActiveRecord::Schema[7.1].define(version: 2026_12_10_000000) do
  create_table "assignments", force: :cascade do |t|
    t.integer "submission_id", null: false
    t.integer "reviewer_id", null: false
    t.text "feedback"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["reviewer_id"], name: "index_assignments_on_reviewer_id"
    t.index ["submission_id", "reviewer_id"], name: "index_assignments_on_submission_id_and_reviewer_id", unique: true
    t.index ["submission_id"], name: "index_assignments_on_submission_id"
  end

  create_table "classrooms", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "memberships", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "classroom_id", null: false
    t.string "role", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["classroom_id", "user_id"], name: "index_memberships_on_classroom_id_and_user_id", unique: true
    t.index ["classroom_id"], name: "index_memberships_on_classroom_id"
    t.index ["user_id"], name: "index_memberships_on_user_id"
  end

  create_table "rounds", force: :cascade do |t|
    t.integer "classroom_id", null: false
    t.string "title", null: false
    t.text "instructions", null: false
    t.datetime "deadline", null: false
    t.boolean "results_open", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["classroom_id"], name: "index_rounds_on_classroom_id"
  end

  create_table "submissions", force: :cascade do |t|
    t.integer "round_id", null: false
    t.integer "user_id", null: false
    t.text "content", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["round_id", "user_id"], name: "index_submissions_on_round_id_and_user_id", unique: true
    t.index ["round_id"], name: "index_submissions_on_round_id"
    t.index ["user_id"], name: "index_submissions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "name", null: false
    t.string "email", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "assignments", "submissions"
  add_foreign_key "assignments", "users", column: "reviewer_id"
  add_foreign_key "memberships", "classrooms"
  add_foreign_key "memberships", "users"
  add_foreign_key "rounds", "classrooms"
  add_foreign_key "submissions", "rounds"
  add_foreign_key "submissions", "users"
end
