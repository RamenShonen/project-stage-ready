Given("a production with an assigned crew member and a production manager") do
  @password = "synthetic-test-password"
  @organization = Organization.create!(name: "Aurora Live")
  @production = @organization.productions.create!(
    name: "Harbour Lights Live", venue: "Harbour Theatre", show_date: Date.current, crew_call_at: Time.current
  )
  @manager = User.create!(email: "pm.aurora@example.test", password: @password)
  @crew = User.create!(email: "crew.aurora@example.test", password: @password)
  @organization.memberships.create!(user: @manager, role: :production_manager)
  membership = @organization.memberships.create!(user: @crew, role: :crew_member)
  @production.production_assignments.create!(membership: membership)
end

When("the crew member reports a critical audio issue") do
  sign_in_through_form(@crew)
  click_link @organization.name
  click_link @production.name
  click_link "Issues"
  fill_in "Issue title", with: "Wireless rack failure"
  select "Audio", from: "Department"
  select "Critical", from: "Severity"
  click_button "Report issue"
  assert_text "Issue reported."
end

Then("the manager cannot mark the production Ready") do
  click_button "Sign out"
  sign_in_through_form(@manager)
  click_link @organization.name
  click_link @production.name
  click_button "Mark Ready"
  assert_text "Ready approval blocked."
  assert_text "Critical issue open: Wireless rack failure"
end

When("the manager resolves the issue with a note") do
  click_link "Issues"
  within(find("li", text: "Wireless rack failure")) do
    fill_in "Resolution note", with: "Replacement rack tested"
    click_button "Resolve issue"
  end
  assert_text "Issue resolved."
  assert_text "Replacement rack tested"
end

When("the manager marks the production Ready") do
  click_link "Show details"
  click_button "Mark Ready"
end

Then("the production shows a Ready approval with its approver") do
  assert_text "Production marked Ready."
  assert_text "Ready · Approved by #{@manager.email}"
  assert_text "Approval history"
end
