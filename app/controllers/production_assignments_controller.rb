class ProductionAssignmentsController < ApplicationController
  include ProductionAccess

  before_action :set_production
  before_action :require_manager, only: :create

  def index
    @assignment = @production.production_assignments.build
    load_roster
  end

  def create
    attributes = params.expect(production_assignment: %i[membership_id display_name department position])
    membership_id = attributes.delete(:membership_id)
    crew = @organization.memberships.crew_member.find(membership_id) if membership_id.present?
    @assignment = @production.production_assignments.build(attributes.merge(membership: crew))

    if @assignment.save
      redirect_to organization_production_crew_assignments_path(@organization, @production),
        status: :see_other, notice: "Crew member added."
    else
      load_roster
      render :index, status: 422
    end
  end

  private

  def load_roster
    @assignments = @production.production_assignments.includes(membership: :user).order(:id).to_a
    return unless @membership.production_manager?

    assigned_ids = @production.production_assignments.select(:membership_id)
    @available_crew = @organization.memberships.crew_member.where.not(id: assigned_ids)
      .joins(:user).includes(:user).order("users.email")
  end
end
