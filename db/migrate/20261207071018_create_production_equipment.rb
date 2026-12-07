class CreateProductionEquipment < ActiveRecord::Migration[8.1]
  def change
    enable_extension "btree_gist"

    create_table :equipment_items do |t|
      t.references :organization, null: false, foreign_key: true, index: false
      t.string :name, null: false
      t.string :condition, default: "operational", null: false
      t.timestamps
      t.index %i[organization_id name], unique: true
      t.check_constraint "condition IN ('operational', 'broken', 'under_repair', 'retired')",
        name: "equipment_items_valid_condition"
    end

    create_table :equipment_reservations do |t|
      t.references :production, null: false, foreign_key: true
      t.references :equipment_item, null: false, foreign_key: true
      t.datetime :starts_at, null: false
      t.datetime :ends_at, null: false
      t.datetime :cancelled_at
      t.timestamps
      t.check_constraint "starts_at < ends_at", name: "equipment_reservations_valid_interval"
    end

    add_exclusion_constraint :equipment_reservations,
      "equipment_item_id WITH =, tsrange(starts_at, ends_at, '[)') WITH &&",
      using: :gist, where: "cancelled_at IS NULL", name: "equipment_reservations_no_overlap"

    create_table :external_rentals do |t|
      t.references :production, null: false, foreign_key: true
      t.string :vendor_name, null: false
      t.string :item_name, null: false
      t.integer :quantity, default: 1, null: false
      t.string :booking_reference
      t.boolean :required, default: true, null: false
      t.string :status, default: "requested", null: false
      t.timestamps
      t.check_constraint "quantity > 0", name: "external_rentals_positive_quantity"
      t.check_constraint "status IN ('requested', 'confirmed', 'received', 'returned', 'cancelled')",
        name: "external_rentals_valid_status"
    end
  end
end
