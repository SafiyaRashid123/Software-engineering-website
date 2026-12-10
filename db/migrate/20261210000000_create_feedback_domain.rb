class CreateFeedbackDomain < ActiveRecord::Migration[7.1]
  def change
    create_table :users do |t|
      t.string :name, null: false
      t.string :email, null: false
      t.string :password_digest, null: false
      t.timestamps
    end
    add_index :users, :email, unique: true
    create_table :classrooms do |t|
      t.string :name, null: false
      t.timestamps
    end
    create_table :memberships do |t|
      t.references :user, null: false, foreign_key: true
      t.references :classroom, null: false, foreign_key: true
      t.string :role, null: false
      t.timestamps
    end
    add_index :memberships, [:classroom_id, :user_id], unique: true
    create_table :rounds do |t|
      t.references :classroom, null: false, foreign_key: true
      t.string :title, null: false
      t.text :instructions, null: false
      t.datetime :deadline, null: false
      t.boolean :results_open, null: false, default: false
      t.timestamps
    end
    create_table :submissions do |t|
      t.references :round, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.text :content, null: false
      t.timestamps
    end
    add_index :submissions, [:round_id, :user_id], unique: true
    create_table :assignments do |t|
      t.references :submission, null: false, foreign_key: true
      t.references :reviewer, null: false, foreign_key: { to_table: :users }
      t.text :feedback
      t.timestamps
    end
    add_index :assignments, [:submission_id, :reviewer_id], unique: true
  end
end
