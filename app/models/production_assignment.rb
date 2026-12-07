class ProductionAssignment < ApplicationRecord
  belongs_to :membership
  belongs_to :production
  has_many :checklist_tasks

  normalizes :display_name, :department, :position, with: ->(value) { value.strip.presence }
  validates :department, inclusion: { in: Production::DEPARTMENTS }, allow_nil: true
  validates :production_id, uniqueness: { scope: :membership_id }
  validate :membership_belongs_to_production_organization
  validate :membership_is_crew, if: -> { new_record? || will_save_change_to_membership_id? }

  def crew_name
    display_name.presence || membership.user.email
  end

  private

  def membership_is_crew
    return if membership.nil? || membership.crew_member?

    errors.add(:membership, "must be a crew member")
  end

  def membership_belongs_to_production_organization
    return unless membership && production
    return if membership.organization == production.organization

    errors.add(:membership, "must belong to the production's organization")
  end
end
