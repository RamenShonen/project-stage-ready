require "digest"

class ProductionReadiness
  def initialize(production)
    @production = production
    @checklist_tasks = production.checklist_tasks.where(required: true).order(:id).to_a
    @critical_issues = production.production_issues.critical.order(:id).to_a
    @rentals = production.external_rentals.where(required: true).order(:id).to_a
    @reservations = production.equipment_reservations.includes(:equipment_item).order(:id).to_a
  end

  def blockers
    @blockers ||= [
      *missing_show_details,
      *@checklist_tasks.reject(&:completed?).map { |task| "Required task incomplete: #{task.title}" },
      *@critical_issues.reject(&:resolved_at?).map { |issue| "Critical issue open: #{issue.title}" },
      *equipment_blockers,
      *rental_blockers
    ]
  end

  def approved?(approval)
    approval.present? && blockers.empty? && approval.readiness_digest == digest
  end

  def digest
    @digest ||= Digest::SHA256.hexdigest([
      @production.attributes.values_at("name", "venue", "show_date", "crew_call_at"),
      versions(@checklist_tasks),
      versions(@critical_issues),
      versions(@rentals),
      reservations_for_required_gear.map do |reservation|
        [ reservation.id, stamp(reservation), reservation.equipment_item.condition, stamp(reservation.equipment_item) ]
      end
    ].to_json)
  end

  private

  def missing_show_details
    %i[name venue show_date crew_call_at].filter_map do |attribute|
      "Missing production detail: #{attribute.to_s.humanize}" if @production.public_send(attribute).blank?
    end
  end

  def equipment_blockers
    @reservations.select(&:required?).group_by(&:equipment_item_id).filter_map do |item_id, requirements|
      item = requirements.first.equipment_item
      active = @reservations.select { |reservation| reservation.equipment_item_id == item_id && !reservation.cancelled_at? }
      if !item.operational?
        "Required equipment unavailable: #{item.name} (#{item.condition.humanize})"
      elsif requirements.any? { |required| !covered?(required, active) }
        "Required equipment needs a reservation: #{item.name}"
      end
    end
  end

  def covered?(required, active)
    active.any? { |reservation| reservation.starts_at <= required.starts_at && reservation.ends_at >= required.ends_at }
  end

  def rental_blockers
    @rentals.reject { |rental| rental.confirmed? || rental.received? }.map do |rental|
      "Required rental not available: #{rental.item_name} (#{rental.status.humanize})"
    end
  end

  def reservations_for_required_gear
    required_item_ids = @reservations.select(&:required?).map(&:equipment_item_id)
    @reservations.select { |reservation| required_item_ids.include?(reservation.equipment_item_id) }
  end

  def versions(records)
    records.map { |record| [ record.id, stamp(record) ] }
  end

  def stamp(record)
    record.updated_at.utc.iso8601(6)
  end
end
