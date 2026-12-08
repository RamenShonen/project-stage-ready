class ProductionEquipmentController < ApplicationController
  include ProductionAccess

  before_action :set_production
  before_action :require_manager, except: :show
  around_action :use_hong_kong_time

  def show
    load_plan
  end

  def reserve
    attributes = params.expect(equipment_reservation: %i[equipment_item_id starts_on ends_on required])
    item_id = attributes.delete(:equipment_item_id)
    item = @organization.equipment_items.find(item_id) if item_id.present?
    @reservation = @production.equipment_reservations.build(attributes.merge(equipment_item: item))
    if @reservation.book_by_date
      redirect_to_plan("Equipment reserved.")
    else
      render_plan_with_errors
    end
  end

  def cancel_reservation
    @production.equipment_reservations.find(params.expect(:reservation_id)).cancel!
    redirect_to_plan("Reservation cancelled.")
  end

  def update_reservation_requirement
    reservation = @production.equipment_reservations.find(params.expect(:reservation_id))
    reservation.update!(params.expect(equipment_reservation: [ :required ]))
    redirect_to_plan("Reservation requirement updated.")
  end

  def add_rental
    attributes = params.expect(external_rental: %i[vendor_name item_name quantity booking_reference required])
    @rental = @production.external_rentals.build(attributes)
    if @rental.save
      redirect_to_plan("External rental added.")
    else
      render_plan_with_errors
    end
  end

  def update_rental
    @updated_rental = @production.external_rentals.find(params.expect(:rental_id))
    status = params.expect(external_rental: [ :status ])[:status]
    if @updated_rental.with_lock { @updated_rental.update(status: status) }
      redirect_to_plan("Rental status updated.")
    else
      render_plan_with_errors
    end
  end

  def update_rental_requirement
    rental = @production.external_rentals.find(params.expect(:rental_id))
    rental.update!(params.expect(external_rental: [ :required ]))
    redirect_to_plan("Rental requirement updated.")
  end

  private

  def load_plan
    @reservations = @production.equipment_reservations.includes(:equipment_item).order(:starts_at, :id)
    @rentals = @production.external_rentals.order(:id)
    return unless @membership.production_manager?

    @reservation ||= @production.equipment_reservations.build(
      starts_on: @production.show_date, ends_on: @production.show_date
    )
    @rental ||= @production.external_rentals.build
    @bookable_items = @organization.equipment_items.operational.order(:name)
  end

  def render_plan_with_errors
    load_plan
    render :show, status: 422
  end

  def redirect_to_plan(notice)
    redirect_to organization_production_equipment_plan_path(@organization, @production),
      status: :see_other, notice: notice
  end
end
