class ProductionApproval < ApplicationRecord
  belongs_to :production
  belongs_to :approved_by, class_name: "User"

  validates :readiness_digest, presence: true
end
