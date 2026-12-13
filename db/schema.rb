ActiveRecord::Schema[8.1].define(version: 2026_12_06_150129) do
  create_table "assessment_items", force: :cascade do |t|
    t.integer "course_id", null: false
    t.string "title", null: false
    t.decimal "weight", precision: 5, scale: 4, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["course_id", "title"], name: "index_assessment_items_on_course_id_and_title", unique: true
    t.index ["course_id"], name: "index_assessment_items_on_course_id"
  end

  create_table "courses", force: :cascade do |t|
    t.integer "instructor_id", null: false
    t.string "code", null: false
    t.string "name", null: false
    t.string "semester", null: false
    t.text "catalog_data"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code", "semester"], name: "index_courses_on_code_and_semester", unique: true
    t.index ["instructor_id"], name: "index_courses_on_instructor_id"
    t.index ["semester"], name: "index_courses_on_semester"
  end

  create_table "enrollments", force: :cascade do |t|
    t.integer "student_id", null: false
    t.integer "course_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["course_id"], name: "index_enrollments_on_course_id"
    t.index ["student_id", "course_id"], name: "index_enrollments_on_student_id_and_course_id", unique: true
    t.index ["student_id"], name: "index_enrollments_on_student_id"
  end

  create_table "grades", force: :cascade do |t|
    t.integer "enrollment_id", null: false
    t.integer "assessment_item_id", null: false
    t.integer "score", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["assessment_item_id"], name: "index_grades_on_assessment_item_id"
    t.index ["enrollment_id", "assessment_item_id"], name: "index_grades_on_enrollment_id_and_assessment_item_id", unique: true
    t.index ["enrollment_id"], name: "index_grades_on_enrollment_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "type", null: false
    t.string "name", null: false
    t.string "surname", null: false
    t.string "email", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["type"], name: "index_users_on_type"
  end

  add_foreign_key "assessment_items", "courses"
  add_foreign_key "courses", "users", column: "instructor_id"
  add_foreign_key "enrollments", "courses"
  add_foreign_key "enrollments", "users", column: "student_id"
  add_foreign_key "grades", "assessment_items"
  add_foreign_key "grades", "enrollments"
end
