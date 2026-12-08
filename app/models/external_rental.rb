class ExternalRental < ApplicationRecord
  STATUS_TRANSITIONS = {
    "requested" => %w[confirmed cancelled].freeze,
    "confirmed" => %w[received cancelled].freeze,
    "received" => %w[returned].freeze
  }.freeze

  belongs_to :production
  enum :status, {
    requested: "requested", confirmed: "confirmed", received: "received", returned: "returned", cancelled: "cancelled"
  }, validate: true

  normalizes :vendor_name, :item_name, with: ->(value) { value.strip }
  validates :vendor_name, :item_name, presence: true
  validates :quantity, numericality: { only_integer: true, greater_than: 0 }
  validates :required, inclusion: { in: [ true, false ] }
  validate :status_follows_rental_workflow

  def allowed_next_statuses
    STATUS_TRANSITIONS.fetch(status, [])
  end

  private

  def status_follows_rental_workflow
    if new_record?
      errors.add(:status, "must start as requested") unless requested?
    elsif will_save_change_to_status? && !STATUS_TRANSITIONS.fetch(status_in_database, []).include?(status)
      errors.add(:status, "cannot change from #{status_in_database.humanize} to #{status.to_s.humanize}")
    end
  end
end
