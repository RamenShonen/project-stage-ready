class EquipmentItem < ApplicationRecord
  belongs_to :organization
  has_many :equipment_reservations

  enum :condition, { operational: "operational", broken: "broken", under_repair: "under_repair", retired: "retired" },
    validate: true

  normalizes :name, with: ->(name) { name.strip }
  validates :name, presence: true, uniqueness: { scope: :organization_id }
end
