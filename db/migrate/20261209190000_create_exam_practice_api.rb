class CreateExamPracticeApi < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :name, null: false
      t.string :email, null: false
      t.string :password_digest, null: false
      t.string :role, null: false, default: "student"
      t.boolean :active, null: false, default: true
      t.timestamps
    end
    add_index :users, :email, unique: true

    create_table :exam_types do |t|
      t.string :name, null: false
      t.timestamps
    end
    add_index :exam_types, :name, unique: true

    create_table :subjects do |t|
      t.string :name, null: false
      t.timestamps
    end
    add_index :subjects, :name, unique: true

    create_table :exam_type_subjects do |t|
      t.references :exam_type, null: false, foreign_key: true
      t.references :subject, null: false, foreign_key: true
      t.timestamps
    end
    add_index :exam_type_subjects, [ :exam_type_id, :subject_id ], unique: true

    create_table :exam_sessions do |t|
      t.references :user, null: false, foreign_key: true
      t.references :exam_type, null: false, foreign_key: true
      t.references :subject, foreign_key: true
      t.integer :year
      t.datetime :started_at
      t.datetime :finished_at
      t.integer :score
      t.timestamps
    end

    create_table :questions do |t|
      t.references :exam_type, null: false, foreign_key: true
      t.references :subject, null: false, foreign_key: true
      t.integer :year
      t.text :body, null: false
      t.timestamps
    end

    create_table :question_options do |t|
      t.references :question, null: false, foreign_key: true
      t.string :label, null: false
      t.text :body, null: false
      t.boolean :correct, null: false, default: false
      t.timestamps
    end

    create_table :attempts do |t|
      t.references :exam_session, null: false, foreign_key: true
      t.references :question, null: false, foreign_key: true
      t.references :question_option, foreign_key: true
      t.boolean :is_correct
      t.timestamps
    end
  end
end
