class Membership < ApplicationRecord
  belongs_to :user
  belongs_to :organization
  has_many :production_assignments

  enum :role, { production_manager: "production_manager", crew_member: "crew_member" }, validate: true
  validates :user_id, uniqueness: { scope: :organization_id }
end
