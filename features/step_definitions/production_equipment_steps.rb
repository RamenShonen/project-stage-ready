Given("a production manager with two shows in the same production house") do
  @password = "synthetic-test-password"
  @organization = Organization.create!(name: "Aurora Live")
  @manager = User.create!(email: "pm.aurora@example.test", password: @password)
  @organization.memberships.create!(user: @manager, role: :production_manager)
  show_details = { venue: "Harbour Theatre", show_date: Date.new(2026, 12, 9), crew_call_at: Time.utc(2026, 12, 9, 5) }
  @first_show = @organization.productions.create!(show_details.merge(name: "First Show"))
  @second_show = @organization.productions.create!(show_details.merge(name: "Second Show"))
end

When("the manager adds an operational wireless rack to the inventory") do
  sign_in_through_form(@manager)
  click_link @organization.name
  click_link "Equipment inventory"
  fill_in "Equipment name", with: "Wireless Rack A"
  select "Operational", from: "Condition"
  click_button "Add equipment"
  assert_text "Equipment added."
end

When("reserves the rack for the first show") do
  click_link "Back to productions"
  click_link @first_show.name
  click_link "Equipment"
  request_wireless_rack
  assert_text "Equipment reserved."
end

Then("a reservation for the same rack and date on the second show is rejected") do
  click_link "All productions"
  click_link @second_show.name
  click_link "Equipment"
  request_wireless_rack
  assert_text "This item is already reserved during those dates."
end

When("the manager records and confirms an external rental for the second show") do
  fill_in "Rental vendor", with: "Demo Rental Co"
  fill_in "Rental item", with: "Wireless Rack Rental"
  fill_in "Quantity", with: "1"
  click_button "Add external rental"
  click_button "Mark confirmed"
end

Then("the show displays a confirmed external rental") do
  within(find("li", text: "Wireless Rack Rental")) do
    assert_text "Demo Rental Co"
    assert_text "Confirmed"
  end
end

def request_wireless_rack
  select "Wireless Rack A", from: "Equipment item"
  find_field "Start date", with: "2026-12-09"
  find_field "End date", with: "2026-12-09"
  click_button "Reserve equipment"
end
