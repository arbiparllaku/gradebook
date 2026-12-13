class CreateCourses < ActiveRecord::Migration[8.1]
  def change
    create_table :courses do |t|
      t.references :instructor, null: false, foreign_key: { to_table: :users }
      t.string :code, null: false
      t.string :name, null: false
      t.string :semester, null: false
      t.text :catalog_data
      t.timestamps
    end
    add_index :courses, [ :code, :semester ], unique: true
    add_index :courses, :semester
  end
end
