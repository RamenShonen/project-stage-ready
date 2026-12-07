class Production < ApplicationRecord
  belongs_to :organization
  has_many :production_assignments

  validates :name, :venue, :show_date, :crew_call_at, presence: true
end
