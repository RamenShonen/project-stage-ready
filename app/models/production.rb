class Production < ApplicationRecord
  belongs_to :organization

  validates :name, :venue, :show_date, :crew_call_at, presence: true
end
