class AddIssuesAndReadyApprovals < ActiveRecord::Migration[8.1]
  def change
    add_column :equipment_reservations, :required, :boolean, null: false, default: true

    create_table :production_issues do |t|
      t.references :production, null: false, foreign_key: true
      t.references :reported_by, null: false, foreign_key: { to_table: :users }
      t.references :resolved_by, foreign_key: { to_table: :users }
      t.string :title, null: false
      t.string :department, null: false
      t.string :severity, null: false, default: "normal"
      t.text :description
      t.text :resolution_note
      t.datetime :resolved_at
      t.timestamps
      t.check_constraint "severity IN ('normal', 'critical')", name: "production_issues_valid_severity"
      t.check_constraint "(resolved_at IS NULL AND resolved_by_id IS NULL AND resolution_note IS NULL) OR " \
        "(resolved_at IS NOT NULL AND resolved_by_id IS NOT NULL AND resolution_note IS NOT NULL)",
        name: "production_issues_resolution_details"
    end

    create_table :production_approvals do |t|
      t.references :production, null: false, foreign_key: true, index: false
      t.references :approved_by, null: false, foreign_key: { to_table: :users }
      t.string :readiness_digest, null: false
      t.timestamps
      t.index %i[production_id id]
    end
  end
end
