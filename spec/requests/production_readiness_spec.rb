require "rails_helper"

RSpec.describe "Production issues and readiness", type: :request do
  let(:password) { "synthetic-test-password" }
  let!(:organization) { Organization.create!(name: "Aurora Live") }
  let!(:other_organization) { Organization.create!(name: "Northline Events") }
  let!(:production) do
    organization.productions.create!(
      name: "Harbour Lights Live", venue: "Harbour Theatre", show_date: Date.new(2026, 12, 9), crew_call_at: Time.current
    )
  end
  let!(:manager) { create_membership("manager@example.test", organization, :production_manager) }
  let!(:crew) { create_membership("crew@example.test", organization, :crew_member) }
  let!(:other_manager) { create_membership("other@example.test", other_organization, :production_manager) }
  let!(:assignment) { production.production_assignments.create!(membership: crew) }
  let(:show_path) { organization_production_path(organization, production) }
  let(:issues_path) { organization_production_issues_path(organization, production) }
  let(:approve_path) { approve_ready_organization_production_path(organization, production) }

  it "records the signed-in Crew member as reporter and requires a manager to resolve with a note" do
    sign_in(crew)
    post issues_path, params: { production_issue: {
      title: "Wireless rack failure", department: "Audio", severity: "critical", reported_by_id: manager.user_id
    } }
    issue = production.production_issues.sole
    expect(issue.reported_by).to eq(crew.user)
    expect(issue).to be_critical

    patch resolution_path(issue), params: { production_issue: { resolution_note: "Replaced" } }
    expect(response).to have_http_status(:forbidden)
    expect(issue.reload.resolved_at).to be_nil

    sign_in(manager)
    patch resolution_path(issue), params: { production_issue: { resolution_note: " " } }
    expect(response).to have_http_status(422)
    expect(response.body).to include("Resolution note can&#39;t be blank")
    expect(issue.reload.resolved_at).to be_nil

    patch resolution_path(issue), params: { production_issue: { resolution_note: "Replaced the rack" } }
    expect(response).to redirect_to(issues_path)
    expect(issue.reload.resolved_by).to eq(manager.user)
    expect(issue.resolution_note).to eq("Replaced the rack")
    expect(issue.resolved_at).to be_present

    patch resolution_path(issue), params: { production_issue: { resolution_note: "Overwrite history" } }
    expect(issue.reload.resolution_note).to eq("Replaced the rack")
  end

  it "blocks read and write access to another company's issues and approval" do
    issue = create_issue("Wireless rack failure", :critical)
    sign_in(other_manager)

    get issues_path
    expect(response).to have_http_status(:not_found)
    expect {
      post issues_path, params: { production_issue: { title: "Foreign issue", department: "Audio", severity: "critical" } }
    }.not_to change(ProductionIssue, :count)
    expect(response).to have_http_status(:not_found)
    patch resolution_path(issue), params: { production_issue: { resolution_note: "Foreign resolution" } }
    expect(response).to have_http_status(:not_found)
    patch approve_path
    expect(response).to have_http_status(:not_found)
  end

  it "rejects Crew approval and prevents a manager from approving while any blocker remains" do
    task = production.checklist_tasks.create!(title: "Finish audio check", department: "Audio", production_assignment: assignment)
    issue = create_issue("Wireless rack failure", :critical)
    equipment = organization.equipment_items.create!(name: "RF Rack")
    reservation = production.equipment_reservations.create!(
      equipment_item: equipment, starts_at: Time.utc(2026, 12, 9, 6), ends_at: Time.utc(2026, 12, 9, 8)
    )
    rental = production.external_rentals.create!(item_name: "LED bars", vendor_name: "Demo Rental Co")
    equipment.update!(condition: :under_repair)

    sign_in(crew)
    get show_path
    expect(response.body).to include("<strong>Not ready</strong>")
    expect(response.body).not_to include("Required task incomplete: Finish audio check")
    patch approve_path
    expect(response).to have_http_status(:forbidden)

    sign_in(manager)
    expect { patch approve_path }.not_to change(ProductionApproval, :count)
    expect(response).to have_http_status(422)
    expect(response.body).to include(
      "Required task incomplete: Finish audio check", "Critical issue open: Wireless rack failure",
      "Required equipment unavailable: RF Rack", "Required rental not available: LED bars"
    )

    task.complete!
    issue.resolve(by: manager.user, note: "Replaced the rack")
    equipment.update!(condition: :operational)
    reservation.cancel!
    rental.update!(status: :confirmed)

    patch approve_path
    expect(response).to have_http_status(422)
    expect(response.body).to include("Required equipment needs a reservation: RF Rack")

    production.equipment_reservations.create!(
      equipment_item: equipment, starts_at: reservation.starts_at, ends_at: reservation.ends_at
    )
    expect { patch approve_path }.to change(ProductionApproval, :count).by(1)
    expect(response).to redirect_to(show_path)
    follow_redirect!
    expect(response.body).to include("<strong>Ready</strong>", "Approval history", manager.user.email)
    expect { patch approve_path }.not_to change(ProductionApproval, :count)
  end

  it "requires a new approval after a critical issue is reported and resolved" do
    sign_in(manager)
    patch approve_path
    prior_approval = production.production_approvals.sole

    create_issue("Schedule clarification", :normal)
    get show_path
    expect(response.body).to include("<strong>Ready</strong>")

    issue = create_issue("Rig inspection", :critical)
    get show_path
    expect(response.body).to include("<strong>Not ready</strong>", "Critical issue open: Rig inspection")

    issue.resolve(by: manager.user, note: "Passed the inspection")
    get show_path
    expect(response.body).to include("<strong>Awaiting approval</strong>")
    expect { patch approve_path }.to change(ProductionApproval, :count).by(1)
    expect(production.production_approvals).to include(prior_approval)
  end

  it "lets a manager explicitly make cancelled equipment and rentals optional" do
    equipment = organization.equipment_items.create!(name: "Spare rack")
    reservation = production.equipment_reservations.create!(
      equipment_item: equipment, starts_at: Time.utc(2026, 12, 9, 6), ends_at: Time.utc(2026, 12, 9, 8)
    )
    reservation.cancel!
    rental = production.external_rentals.create!(item_name: "Spare stand", vendor_name: "Demo Rental Co")
    rental.update!(status: :cancelled)
    sign_in(manager)

    expect { patch approve_path }.not_to change(ProductionApproval, :count)
    expect(response.body).to include("Required rental not available: Spare stand (Cancelled)")

    patch update_reservation_requirement_organization_production_equipment_plan_path(organization, production,
      reservation_id: reservation.id), params: { equipment_reservation: { required: "false" } }
    patch update_rental_requirement_organization_production_equipment_plan_path(organization, production,
      rental_id: rental.id), params: { external_rental: { required: "false" } }

    expect(reservation.reload).not_to be_required
    expect(rental.reload).not_to be_required
    expect { patch approve_path }.to change(ProductionApproval, :count).by(1)
  end

  def create_membership(email, company, role)
    user = User.create!(email: email, password: password)
    company.memberships.create!(user: user, role: role)
  end

  def sign_in(membership)
    post session_path, params: { login: { email: membership.user.email, password: password } }
    expect(response).to redirect_to(root_path)
  end

  def create_issue(title, severity)
    production.production_issues.create!(title: title, department: "Audio", severity: severity, reported_by: crew.user)
  end

  def resolution_path(issue)
    resolve_organization_production_issue_path(organization, production, issue)
  end
end
