require "rails_helper"

RSpec.describe "Production equipment", type: :request do
  let(:password) { "synthetic-test-password" }
  let!(:organization) { Organization.create!(name: "Aurora Live") }
  let!(:other_organization) { Organization.create!(name: "Northline Events") }
  let!(:manager) { create_membership("manager@example.test", organization, :production_manager) }
  let!(:crew) { create_membership("crew@example.test", organization, :crew_member) }
  let!(:production) { create_production(organization, "Harbour Lights Live") }
  let!(:other_production) { create_production(organization, "Another Show") }
  let!(:item) { organization.equipment_items.create!(name: "Wireless Rack A") }
  let!(:foreign_item) { other_organization.equipment_items.create!(name: "Foreign Rack") }
  let(:dates) { { starts_on: "2026-12-09", ends_on: "2026-12-09" } }

  it "lets a manager add gear, edit its condition, and filter the local inventory" do
    sign_in(manager)

    expect {
      post organization_equipment_items_path(organization), params: {
        equipment_item: { name: "Stagebox A", condition: "operational", organization_id: other_organization.id }
      }
    }.to change { organization.equipment_items.count }.by(1)

    stagebox = organization.equipment_items.find_by!(name: "Stagebox A")
    get edit_organization_equipment_item_path(organization, stagebox)
    expect(response).to have_http_status(:ok)

    patch organization_equipment_item_path(organization, stagebox),
      params: { equipment_item: { condition: "under_repair" } }
    expect(stagebox.reload).to be_under_repair

    get organization_equipment_items_path(organization), params: { condition: "under_repair" }
    expect(response.body).to include("Stagebox A")
    expect(response.body).not_to include(item.name, foreign_item.name)

    get edit_organization_equipment_item_path(organization, foreign_item)
    expect(response).to have_http_status(:not_found)
  end

  it "books the whole Hong Kong calendar day and rejects a same-date reservation for another show" do
    sign_in(manager)
    book(production)
    reservation = production.equipment_reservations.sole
    expect(reservation.starts_at).to eq(Time.utc(2026, 12, 8, 16))
    expect(reservation.ends_at).to eq(Time.utc(2026, 12, 9, 16))
    expect(response).to redirect_to(organization_production_equipment_plan_path(organization, production))

    expect { book(other_production) }.not_to change(EquipmentReservation, :count)
    expect(response).to have_http_status(422)
    expect(response.body).to include(EquipmentReservation::CONFLICT_MESSAGE)

    patch cancel_reservation_organization_production_equipment_plan_path(organization, production, reservation_id: reservation.id)
    expect(reservation.reload.cancelled_at).to be_present
    expect { book(other_production) }.to change(EquipmentReservation, :count).by(1)
  end

  it "blocks booking foreign or non-operational items even if the request uses their IDs" do
    sign_in(manager)
    expect { book(production, foreign_item) }.not_to change(EquipmentReservation, :count)
    expect(response).to have_http_status(:not_found)

    item.update!(condition: :broken)
    expect { book(production) }.not_to change(EquipmentReservation, :count)
    expect(response).to have_http_status(422)
    expect(response.body).to include("must be operational to reserve it")
  end

  it "tracks an external rental separately from inventory and rejects skipped and foreign updates" do
    sign_in(manager)
    expect {
      post add_rental_organization_production_equipment_plan_path(organization, production), params: {
        external_rental: { vendor_name: "Demo Rental Co", item_name: "LED bars", quantity: 2, status: "confirmed" }
      }
    }.not_to change(EquipmentItem, :count)

    rental = production.external_rentals.sole
    expect(rental).to be_requested
    patch update_rental_organization_production_equipment_plan_path(organization, other_production, rental_id: rental.id),
      params: { external_rental: { status: "confirmed" } }
    expect(response).to have_http_status(:not_found)

    path = update_rental_organization_production_equipment_plan_path(organization, production, rental_id: rental.id)
    patch path, params: { external_rental: { status: "received" } }
    expect(response).to have_http_status(422)
    expect(rental.reload).to be_requested

    patch path, params: { external_rental: { status: "confirmed" } }
    expect(rental.reload).to be_confirmed
  end

  it "lets assigned crew see the plan but prevents inventory access and equipment or rental changes" do
    production.production_assignments.create!(membership: crew)
    rental = production.external_rentals.create!(vendor_name: "Demo Rental Co", item_name: "LED bars")
    sign_in(crew)

    get organization_production_equipment_plan_path(organization, production)
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("LED bars")
    expect(response.body).not_to include("Reserve equipment")

    get organization_production_equipment_plan_path(organization, other_production)
    expect(response).to have_http_status(:not_found)
    get organization_equipment_items_path(organization)
    expect(response).to have_http_status(:forbidden)
    expect { book(production) }.not_to change(EquipmentReservation, :count)
    expect(response).to have_http_status(:forbidden)

    patch update_rental_organization_production_equipment_plan_path(organization, production, rental_id: rental.id),
      params: { external_rental: { status: "confirmed" } }
    expect(response).to have_http_status(:forbidden)
    expect(rental.reload).to be_requested
  end

  def create_production(company, name)
    company.productions.create!(name: name, venue: "Demo Theatre", show_date: Date.current, crew_call_at: Time.current)
  end

  def create_membership(email, company, role)
    user = User.create!(email: email, password: password)
    company.memberships.create!(user: user, role: role)
  end

  def sign_in(membership)
    post session_path, params: { login: { email: membership.user.email, password: password } }
    expect(response).to redirect_to(root_path)
  end

  def book(show, equipment = item)
    post reserve_organization_production_equipment_plan_path(organization, show), params: {
      equipment_reservation: dates.merge(equipment_item_id: equipment.id)
    }
  end
end
