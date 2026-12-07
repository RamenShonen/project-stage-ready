require "rails_helper"

RSpec.describe Production, type: :model do
  let(:organization) { Organization.create!(name: "Aurora Live") }
  let(:production_details) do
    {
      name: "Harbour Lights Live",
      venue: "Harbour Theatre",
      show_date: Date.new(2026, 12, 9),
      crew_call_at: Time.iso8601("2026-12-09T14:00:00+08:00")
    }
  end

  it "saves a production through its organization" do
    production = organization.productions.create!(production_details)

    expect(production.reload.organization).to eq(organization)
    expect(production.crew_call_at).to eq(production_details.fetch(:crew_call_at))
  end

  it "lists only the productions belonging to each organization" do
    other_organization = Organization.create!(name: "Northline Events")
    production = organization.productions.create!(production_details)
    other_production = other_organization.productions.create!(production_details.merge(name: "Winter Showcase"))

    expect(organization.productions.reload).to contain_exactly(production)
    expect(other_organization.productions.reload).to contain_exactly(other_production)
  end

  it "requires an organization" do
    production = Production.new(production_details)

    expect(production).not_to be_valid
    expect(production.errors[:organization]).not_to be_empty
  end

  {
    name: "a name",
    venue: "a venue",
    show_date: "a show date",
    crew_call_at: "a crew call time"
  }.each do |attribute, label|
    it "requires #{label}" do
      production = organization.productions.build(production_details.merge(attribute => ""))

      expect(production).not_to be_valid
      expect(production.errors.of_kind?(attribute, :blank)).to be(true)
    end
  end
end
