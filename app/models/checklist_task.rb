class ChecklistTask < ApplicationRecord
  belongs_to :production
  belongs_to :production_assignment

  normalizes :title, with: ->(title) { title.strip }
  validates :title, presence: true
  validates :department, inclusion: { in: Production::DEPARTMENTS }
  validate :assignee_belongs_to_production

  def completed?
    completed_at.present?
  end

  def complete!
    with_lock { update!(completed_at: Time.current) unless completed? }
  end

  private

  def assignee_belongs_to_production
    return unless production_assignment && production
    return if production_assignment.production == production

    errors.add(:production_assignment, "must belong to this production")
  end
end
