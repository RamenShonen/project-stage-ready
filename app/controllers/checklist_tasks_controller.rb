class ChecklistTasksController < ApplicationController
  include ProductionAccess

  before_action :set_production
  before_action :require_manager, only: :create

  def index
    @task = @production.checklist_tasks.build
    load_checklist
  end

  def create
    attributes = params.expect(checklist_task: %i[title department due_date required production_assignment_id])
    assignment_id = attributes.delete(:production_assignment_id)
    assignee = active_crew.find(assignment_id) if assignment_id.present?
    @task = @production.checklist_tasks.build(attributes.merge(production_assignment: assignee))

    if @task.save
      redirect_to organization_production_checklist_tasks_path(@organization, @production),
        status: :see_other, notice: "Task added."
    else
      load_checklist
      render :index, status: 422
    end
  end

  def complete
    return head :forbidden unless @membership.crew_member?

    task = visible_tasks.find(params.expect(:id))
    task.complete!
    redirect_to organization_production_checklist_tasks_path(@organization, @production),
      status: :see_other, notice: "Task completed."
  end

  private

  def load_checklist
    @tasks = visible_tasks.includes(production_assignment: { membership: :user }).order(:due_date, :id)
    @assignments = active_crew.includes(membership: :user).order(:id) if @membership.production_manager?
  end

  def active_crew
    @production.production_assignments.joins(:membership).merge(@organization.memberships.crew_member)
  end

  def visible_tasks
    return @production.checklist_tasks if @membership.production_manager?

    @production.checklist_tasks.where(production_assignment_id: @membership.production_assignments.select(:id))
  end
end
