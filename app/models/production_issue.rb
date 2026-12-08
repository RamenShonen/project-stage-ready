class ProductionIssue < ApplicationRecord
  belongs_to :production
  belongs_to :reported_by, class_name: "User"
  belongs_to :resolved_by, class_name: "User", optional: true

  enum :severity, { normal: "normal", critical: "critical" }, validate: true

  normalizes :title, :resolution_note, with: ->(value) { value.strip }
  validates :title, presence: true
  validates :department, inclusion: { in: Production::DEPARTMENTS }
  validates :resolution_note, :resolved_by, presence: true, if: :resolved_at?

  def resolve(by:, note:)
    with_lock do
      resolved_at? || update(resolved_at: Time.current, resolved_by: by, resolution_note: note)
    end
  end
end
