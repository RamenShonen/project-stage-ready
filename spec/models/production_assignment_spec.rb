require "rails_helper"

RSpec.describe ProductionAssignment, type: :model do
  it "rejects a crew assignment from a different production house" do
    home = Organization.create!(name: "Aurora Live")
    other = Organization.create!(name: "Northline Events")
    user = User.create!(email: "crew@example.test", password: "synthetic-test-password")
    membership = home.memberships.create!(user: user, role: :crew_member)
    production = other.productions.create!(
      name: "Other Show", venue: "Demo Theatre", show_date: Date.current, crew_call_at: Time.current
    )

    assignment = described_class.new(membership: membership, production: production)

    expect(assignment).not_to be_valid
    expect(assignment.errors[:membership]).to include("must belong to the production's organization")
  end
end
