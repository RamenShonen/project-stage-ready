require "rails_helper"

RSpec.describe "Production crew and checklist", type: :request do
  let(:password) { "synthetic-test-password" }
  let!(:organization) { Organization.create!(name: "Aurora Live") }
  let!(:other_organization) { Organization.create!(name: "Northline Events") }
  let!(:production) do
    organization.productions.create!(
      name: "Harbour Lights Live", venue: "Harbour Theatre", show_date: Date.current, crew_call_at: Time.current
    )
  end
  let!(:manager) { create_membership("manager@example.test", organization, :production_manager) }
  let!(:crew) { create_membership("crew@example.test", organization, :crew_member) }
  let!(:other_crew) { create_membership("other-crew@example.test", organization, :crew_member) }
  let!(:outsider) { create_membership("outsider@example.test", other_organization, :crew_member) }
  let!(:assignment) { production.production_assignments.create!(membership: crew, display_name: "Angus") }
  let(:roster_path) { organization_production_crew_assignments_path(organization, production) }
  let(:checklist_path) { organization_production_checklist_tasks_path(organization, production) }

  it "lets a manager add crew details and shows the updated crew count" do
    sign_in(manager)

    expect {
      post roster_path, params: { production_assignment: {
        membership_id: other_crew.id, display_name: "Ken", department: "Lighting", position: "Lighting Operator"
      } }
    }.to change { production.production_assignments.count }.by(1)
    follow_redirect!

    expect(response.body).to include("2 crew members", "Ken", "Lighting Operator")
  end

  it "rejects duplicate crew and a crew member from another company" do
    sign_in(manager)

    expect {
      post roster_path, params: { production_assignment: { membership_id: crew.id } }
    }.not_to change(ProductionAssignment, :count)
    expect(response).to have_http_status(422)

    expect {
      post roster_path, params: { production_assignment: { membership_id: outsider.id } }
    }.not_to change(ProductionAssignment, :count)
    expect(response).to have_http_status(:not_found)
  end

  it "lets a manager add an optional checklist task and preserves the due date" do
    sign_in(manager)

    expect {
      post checklist_path, params: { checklist_task: {
        title: "Check RF microphones", department: "Audio", production_assignment_id: assignment.id,
        due_date: "2026-12-08", required: "0"
      } }
    }.to change(ChecklistTask, :count).by(1)

    task = production.checklist_tasks.find_by!(title: "Check RF microphones")
    expect(task.due_date).to eq(Date.new(2026, 12, 8))
    expect(task).not_to be_required
    follow_redirect!
    expect(response.body).to include("Check RF microphones", "Assigned to Angus", "Optional", "Open")
  end

  it "rejects an assignment from a different production even in the same company" do
    sign_in(manager)
    other_production = organization.productions.create!(
      name: "Another Show", venue: "Demo Theatre", show_date: Date.current, crew_call_at: Time.current
    )
    foreign_assignment = other_production.production_assignments.create!(membership: other_crew)

    expect {
      post checklist_path, params: { checklist_task: {
        title: "Check RF microphones", department: "Audio", production_assignment_id: foreign_assignment.id
      } }
    }.not_to change(ChecklistTask, :count)
    expect(response).to have_http_status(:not_found)
  end

  it "shows Crew only their own tasks and lets them complete one without changing its timestamp on retry" do
    other_assignment = production.production_assignments.create!(membership: other_crew)
    other_task = create_task(other_assignment, "Check lighting console")
    task = create_task(assignment, "Check RF microphones")
    sign_in(crew)

    get checklist_path
    expect(response.body).to include(task.title)
    expect(response.body).not_to include(other_task.title, "Add checklist task")

    patch complete_path(other_task)
    expect(response).to have_http_status(:not_found)
    expect(other_task.reload).not_to be_completed

    patch complete_path(task), params: { completed_at: "1999-01-01" }
    expect(response).to redirect_to(checklist_path)
    expect(task.reload).to be_completed
    expect(task.completed_at).to be_within(5.seconds).of(Time.current)
    first_completion = task.completed_at

    patch complete_path(task)
    expect(task.reload.completed_at).to eq(first_completion)
  end

  it "blocks Crew from adding crew or tasks and blocks a manager from completing a crew task" do
    task = create_task(assignment, "Check RF microphones")
    sign_in(crew)

    expect {
      post roster_path, params: { production_assignment: { membership_id: other_crew.id } }
    }.not_to change(ProductionAssignment, :count)
    expect(response).to have_http_status(:forbidden)

    expect {
      post checklist_path, params: { checklist_task: {
        title: "Unauthorised task", department: "Audio", production_assignment_id: assignment.id
      } }
    }.not_to change(ChecklistTask, :count)
    expect(response).to have_http_status(:forbidden)

    sign_in(manager)
    patch complete_path(task)
    expect(response).to have_http_status(:forbidden)
    expect(task.reload).not_to be_completed
  end

  it "keeps the roster and checklist unavailable to crew outside the production" do
    sign_in(other_crew)
    get roster_path
    expect(response).to have_http_status(:not_found)
    get checklist_path
    expect(response).to have_http_status(:not_found)

    sign_in(outsider)
    get roster_path
    expect(response).to have_http_status(:not_found)
  end

  def create_membership(email, organization, role)
    user = User.create!(email: email, password: password)
    organization.memberships.create!(user: user, role: role)
  end

  def sign_in(membership)
    post session_path, params: { login: { email: membership.user.email, password: password } }
    expect(response).to redirect_to(root_path)
  end

  def create_task(assignee, title)
    production.checklist_tasks.create!(production_assignment: assignee, department: "Audio", title: title)
  end

  def complete_path(task)
    complete_organization_production_checklist_task_path(organization, production, task)
  end
end
