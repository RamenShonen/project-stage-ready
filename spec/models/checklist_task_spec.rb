require "rails_helper"

RSpec.describe ChecklistTask, type: :model do
  it "rejects an assignee who belongs to a different production" do
    organization = Organization.create!(name: "Aurora Live")
    crew = User.create!(email: "crew@example.test", password: "synthetic-test-password")
    membership = organization.memberships.create!(user: crew, role: :crew_member)
    show_details = { venue: "Harbour Theatre", show_date: Date.current, crew_call_at: Time.current }
    production = organization.productions.create!(show_details.merge(name: "Harbour Lights Live"))
    other_production = organization.productions.create!(show_details.merge(name: "Winter Showcase"))
    assignment = other_production.production_assignments.create!(membership: membership)

    task = production.checklist_tasks.build(
      title: "Check RF microphones", department: "Audio", production_assignment: assignment
    )

    expect(task).not_to be_valid
    expect(task.errors[:production_assignment]).to include("must belong to this production")
  end
end
