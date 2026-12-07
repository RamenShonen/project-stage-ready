require "rails_helper"

RSpec.describe "Productions", type: :request do
  let!(:organization) { Organization.create!(name: "Aurora Live") }
  let!(:other_organization) { Organization.create!(name: "Northline Events") }
  let(:password) { "synthetic-test-password" }
  let(:manager) { User.create!(email: "manager@example.test", password: password) }
  let(:form_attributes) do
    {
      name: "Harbour Lights Live",
      venue: "Harbour Theatre",
      show_date: "2026-12-09",
      crew_call_at: "2026-12-09T14:00"
    }
  end

  before do
    manager.memberships.create!(organization: organization, role: :production_manager)
    post session_path, params: { login: { email: manager.email, password: password } }
  end

  it "links only to production houses the signed-in account belongs to" do
    get root_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include(organization_productions_path(organization))
    expect(response.body).not_to include(organization_productions_path(other_organization))
  end

  it "renders a form for the selected company" do
    get new_organization_production_path(organization)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("New production", "Crew call time (Hong Kong)")
    expect(response.body).to include(%(action="#{organization_productions_path(organization)}"))
  end

  it "saves the form under the selected company and displays the Hong Kong crew call time" do
    expect {
      post organization_productions_path(organization),
        params: { production: form_attributes.merge(organization_id: other_organization.id) }
    }.to change { organization.productions.count }.by(1)

    production = organization.productions.find_by!(name: form_attributes.fetch(:name))
    expect(production.crew_call_at).to eq(Time.utc(2026, 12, 9, 6))
    expect(response).to have_http_status(:see_other)
    expect(response).to redirect_to(organization_production_path(organization, production))

    follow_redirect!
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Production created.", production.name, "09 Dec 2026, 14:00")
  end

  it "shows a validation error and keeps the entered values when the form is invalid" do
    expect {
      post organization_productions_path(organization), params: { production: form_attributes.merge(name: "") }
    }.not_to change(Production, :count)

    expect(response).to have_http_status(422)
    expect(response.body).to include("Check the form", "Name can&#39;t be blank", form_attributes.fetch(:venue))
  end

  it "lists only productions for the selected company" do
    production = organization.productions.create!(form_attributes)
    other_organization.productions.create!(form_attributes.merge(name: "Winter Showcase"))

    get organization_productions_path(organization)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include(production.name)
    expect(response.body).not_to include("Winter Showcase")
  end

  it "returns 404 when a manager opens another company's production URL" do
    production = other_organization.productions.create!(form_attributes)

    get organization_production_path(other_organization, production)

    expect(response).to have_http_status(:not_found)
  end

  it "returns 404 when the URL pairs a foreign production with the manager's company" do
    production = other_organization.productions.create!(form_attributes)

    get organization_production_path(organization, production)

    expect(response).to have_http_status(:not_found)
  end

  it "rejects a direct creation request sent to another company" do
    expect {
      post organization_productions_path(other_organization), params: { production: form_attributes }
    }.not_to change(Production, :count)

    expect(response).to have_http_status(:not_found)
  end

  context "when signed in as crew" do
    let(:crew) { User.create!(email: "crew@example.test", password: password) }
    let(:assigned_production) { organization.productions.create!(form_attributes) }

    before do
      membership = crew.memberships.create!(organization: organization, role: :crew_member)
      membership.production_assignments.create!(production: assigned_production)
      post session_path, params: { login: { email: crew.email, password: password } }
    end

    it "lists and opens assigned productions only" do
      unassigned = organization.productions.create!(form_attributes.merge(name: "Unassigned Show"))

      get organization_productions_path(organization)
      expect(response.body).to include(assigned_production.name)
      expect(response.body).not_to include(unassigned.name, "New production")

      get organization_production_path(organization, assigned_production)
      expect(response).to have_http_status(:ok)

      get organization_production_path(organization, unassigned)
      expect(response).to have_http_status(:not_found)
    end

    it "cannot create a production even with the direct form URL" do
      get new_organization_production_path(organization)
      expect(response).to redirect_to(organization_productions_path(organization))

      expect {
        post organization_productions_path(organization), params: { production: form_attributes }
      }.not_to change(Production, :count)
      expect(response).to redirect_to(organization_productions_path(organization))
    end
  end
end
