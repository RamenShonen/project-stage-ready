class CreateProductionAccess < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :email, null: false
      t.string :password_digest, null: false
      t.timestamps
      t.index :email, unique: true
    end

    create_table :memberships do |t|
      t.references :user, null: false, foreign_key: true, index: false
      t.references :organization, null: false, foreign_key: true
      t.string :role, null: false
      t.timestamps
      t.index %i[user_id organization_id], unique: true
      t.check_constraint "role IN ('production_manager', 'crew_member')", name: "memberships_valid_role"
    end

    create_table :production_assignments do |t|
      t.references :membership, null: false, foreign_key: true, index: false
      t.references :production, null: false, foreign_key: true
      t.timestamps
      t.index %i[membership_id production_id], unique: true
    end
  end
end
