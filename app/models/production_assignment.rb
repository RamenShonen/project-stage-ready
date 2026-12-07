class ProductionAssignment < ApplicationRecord
  belongs_to :membership
  belongs_to :production

  validates :production_id, uniqueness: { scope: :membership_id }
  validate :membership_belongs_to_production_organization

  private

  def membership_belongs_to_production_organization
    return unless membership && production
    return if membership.organization == production.organization

    errors.add(:membership, "must belong to the production's organization")
  end
end
