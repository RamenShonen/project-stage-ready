Given("Aurora Live and Northline Events each have a production manager") do
  @password = "synthetic-test-password"
  @aurora = Organization.create!(name: "Aurora Live")
  @northline = Organization.create!(name: "Northline Events")
  @aurora_manager = User.create!(email: "pm.aurora@example.test", password: @password)
  @northline_manager = User.create!(email: "pm.northline@example.test", password: @password)
  @aurora.memberships.create!(user: @aurora_manager, role: :production_manager)
  @northline.memberships.create!(user: @northline_manager, role: :production_manager)
end

When("I sign in as the Aurora Live manager") do
  sign_in_through_form(@aurora_manager)
end

When("I create {string} for Aurora Live") do |name|
  click_link "Aurora Live"
  click_link "New production"
  fill_in "Production name", with: name
  fill_in "Venue", with: "Harbour Theatre"
  fill_in "Show date", with: "2026-12-09"
  fill_in "Crew call time (Hong Kong)", with: "2026-12-09T14:00"
  click_button "Create production"
  @production_path = page.current_path
end

Then("I see the saved production details") do
  assert_selector "h1", text: "Harbour Lights Live"
  assert_text "Production created."
  assert_text "09 Dec 2026, 14:00"
end

When("I sign out and sign in as the Northline Events manager") do
  click_button "Sign out"
  sign_in_through_form(@northline_manager)
end

When("I try to open the saved production") do
  visit @production_path
end

Then("the production is unavailable") do
  raise "Expected HTTP 404, got #{page.status_code}" unless page.status_code == 404
  assert_no_text "Harbour Lights Live"
end

def sign_in_through_form(manager)
  visit "/session/new"
  fill_in "Email", with: manager.email
  fill_in "Password", with: @password
  click_button "Sign in"
  assert_selector "h1", text: "Your production houses"
end
