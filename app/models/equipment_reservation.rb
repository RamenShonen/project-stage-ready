class EquipmentReservation < ApplicationRecord
  CONFLICT_MESSAGE = "This item is already reserved during those dates."

  attribute :starts_on, :date
  attribute :ends_on, :date

  belongs_to :production
  belongs_to :equipment_item
  scope :active, -> { where(cancelled_at: nil) }

  validates :starts_at, :ends_at, presence: true
  validates :required, inclusion: { in: [ true, false ] }
  validates :ends_at, comparison: { greater_than: :starts_at }, if: -> { starts_at.present? && ends_at.present? }
  validate :equipment_belongs_to_production_organization
  validate :equipment_is_operational, on: :create
  validate :no_overlapping_reservation

  def book_by_date
    errors.clear
    errors.add(:starts_on, :blank) unless starts_on
    errors.add(:ends_on, :blank) unless ends_on
    errors.add(:ends_on, "must be on or after the start date") if starts_on && ends_on && ends_on < starts_on
    return false if errors.any?

    self.starts_at = starts_on.in_time_zone("Hong Kong")
    self.ends_at = ends_on.next_day.in_time_zone("Hong Kong")
    book
  end

  def booked_from
    starts_at.in_time_zone("Hong Kong").to_date
  end

  def booked_through
    local_end = ends_at.in_time_zone("Hong Kong")
    end_date = local_end.to_date
    local_end == local_end.beginning_of_day ? end_date.prev_day : end_date
  end

  def book
    return save unless equipment_item

    equipment_item.with_lock(requires_new: true) { save }
  rescue ActiveRecord::StatementInvalid => error
    raise unless error.cause.is_a?(PG::ExclusionViolation)

    errors.add(:base, CONFLICT_MESSAGE)
    false
  end

  def cancel!
    with_lock { update!(cancelled_at: Time.current) unless cancelled_at? }
  end

  private

  def equipment_belongs_to_production_organization
    return unless equipment_item && production
    return if equipment_item.organization == production.organization

    errors.add(:equipment_item, "must belong to the production's organization")
  end

  def equipment_is_operational
    return unless equipment_item && !equipment_item.operational?

    errors.add(:equipment_item, "must be operational to reserve it")
  end

  def no_overlapping_reservation
    return unless equipment_item_id && starts_at && ends_at && starts_at < ends_at && !cancelled_at?

    other_reservations = self.class.active.where(equipment_item_id: equipment_item_id).where.not(id: id)
    return unless other_reservations.where("starts_at < ? AND ends_at > ?", ends_at, starts_at).exists?

    errors.add(:base, CONFLICT_MESSAGE)
  end
end
