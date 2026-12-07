class AddCrewDetailsAndChecklistTasks < ActiveRecord::Migration[8.1]
  def change
    add_column :production_assignments, :display_name, :string
    add_column :production_assignments, :department, :string
    add_column :production_assignments, :position, :string

    create_table :checklist_tasks do |t|
      t.references :production, null: false, foreign_key: true
      t.references :production_assignment, null: false, foreign_key: true
      t.string :title, null: false
      t.string :department, null: false
      t.date :due_date
      t.boolean :required, default: true, null: false
      t.datetime :completed_at
      t.timestamps
    end
  end
end
