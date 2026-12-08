class Production < ApplicationRecord
  DEPARTMENTS = %w[Production Audio Lighting Stage].freeze

  belongs_to :organization
  has_many :production_assignments
  has_many :checklist_tasks
  has_many :equipment_reservations
  has_many :external_rentals
  has_many :production_issues
  has_many :production_approvals

  validates :name, :venue, :show_date, :crew_call_at, presence: true
end
