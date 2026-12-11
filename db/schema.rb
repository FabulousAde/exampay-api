ActiveRecord::Schema[8.1].define(version: 2026_12_09_190000) do
  create_table "attempts", force: :cascade do |t|
    t.integer "exam_session_id", null: false
    t.integer "question_id", null: false
    t.integer "question_option_id"
    t.boolean "is_correct"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["exam_session_id"], name: "index_attempts_on_exam_session_id"
    t.index ["question_id"], name: "index_attempts_on_question_id"
    t.index ["question_option_id"], name: "index_attempts_on_question_option_id"
  end

  create_table "exam_sessions", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "exam_type_id", null: false
    t.integer "subject_id"
    t.integer "year"
    t.datetime "started_at"
    t.datetime "finished_at"
    t.integer "score"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["exam_type_id"], name: "index_exam_sessions_on_exam_type_id"
    t.index ["subject_id"], name: "index_exam_sessions_on_subject_id"
    t.index ["user_id"], name: "index_exam_sessions_on_user_id"
  end

  create_table "exam_type_subjects", force: :cascade do |t|
    t.integer "exam_type_id", null: false
    t.integer "subject_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["exam_type_id", "subject_id"], name: "index_exam_type_subjects_on_exam_type_id_and_subject_id", unique: true
    t.index ["subject_id"], name: "index_exam_type_subjects_on_subject_id"
  end

  create_table "exam_types", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_exam_types_on_name", unique: true
  end

  create_table "question_options", force: :cascade do |t|
    t.integer "question_id", null: false
    t.string "label", null: false
    t.text "body", null: false
    t.boolean "correct", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["question_id"], name: "index_question_options_on_question_id"
  end

  create_table "questions", force: :cascade do |t|
    t.integer "exam_type_id", null: false
    t.integer "subject_id", null: false
    t.integer "year"
    t.text "body", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["exam_type_id"], name: "index_questions_on_exam_type_id"
    t.index ["subject_id"], name: "index_questions_on_subject_id"
  end

  create_table "subjects", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_subjects_on_name", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.string "name", null: false
    t.string "email", null: false
    t.string "password_digest", null: false
    t.string "role", default: "student", null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "attempts", "exam_sessions"
  add_foreign_key "attempts", "question_options"
  add_foreign_key "attempts", "questions"
  add_foreign_key "exam_sessions", "exam_types"
  add_foreign_key "exam_sessions", "subjects"
  add_foreign_key "exam_sessions", "users"
  add_foreign_key "exam_type_subjects", "exam_types"
  add_foreign_key "exam_type_subjects", "subjects"
  add_foreign_key "question_options", "questions"
  add_foreign_key "questions", "exam_types"
  add_foreign_key "questions", "subjects"
end
