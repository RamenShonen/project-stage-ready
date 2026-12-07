class CreateProductions < ActiveRecord::Migration[8.0]
  def change
    create_table :productions do |t|
      t.references :organization, null: false, foreign_key: true
      t.string :name, null: false
      t.string :venue, null: false
      t.date :show_date, null: false
      t.datetime :crew_call_at, null: false

      t.timestamps
    end
  end
end
