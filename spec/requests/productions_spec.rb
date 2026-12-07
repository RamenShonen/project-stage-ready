require "rails_helper"

RSpec.describe "Productions", type: :request do
  let!(:organization) { Organization.create!(name: "Aurora Live") }
  let!(:other_organization) { Organization.create!(name: "Northline Events") }
  let(:form_attributes) do
    {
      name: "Harbour Lights Live",
      venue: "Harbour Theatre",
      show_date: "2026-12-09",
      crew_call_at: "2026-12-09T14:00"
    }
  end

  it "links from the company picker to each company's production list" do
    get root_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include(organization_productions_path(organization))
    expect(response.body).to include(organization_productions_path(other_organization))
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

  it "returns 404 when a production ID is paired with a different company" do
    production = organization.productions.create!(form_attributes)

    get organization_production_path(other_organization, production)

    expect(response).to have_http_status(:not_found)
  end
end
