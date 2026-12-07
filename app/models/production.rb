class Production < ApplicationRecord
  DEPARTMENTS = %w[Production Audio Lighting Stage].freeze

  belongs_to :organization
  has_many :production_assignments
  has_many :checklist_tasks

  validates :name, :venue, :show_date, :crew_call_at, presence: true
end
