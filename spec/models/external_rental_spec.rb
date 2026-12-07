require "rails_helper"

RSpec.describe ExternalRental, type: :model do
  let(:production) do
    Organization.create!(name: "Aurora Live").productions.create!(
      name: "Demo Show", venue: "Demo Theatre", show_date: Date.current, crew_call_at: Time.current
    )
  end

  it "requires a positive quantity and starts with a requested status" do
    rental = production.external_rentals.build(vendor_name: "Rental Co", item_name: "Headset", quantity: 0, status: :confirmed)

    expect(rental).not_to be_valid
    expect(rental.errors[:quantity]).not_to be_empty
    expect(rental.errors[:status]).to include("must start as requested")
  end

  it "allows confirmation, receipt and return in order" do
    rental = production.external_rentals.create!(vendor_name: "Rental Co", item_name: "Headset")

    expect(rental.update(status: :received)).to be(false)
    rental.update!(status: :confirmed)
    rental.update!(status: :received)
    rental.update!(status: :returned)

    expect(rental).to be_returned
    expect(rental.allowed_next_statuses).to be_empty
    expect(rental.update(status: :confirmed)).to be(false)
  end
end
