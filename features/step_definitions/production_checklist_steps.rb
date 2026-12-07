Given("a production with a manager and an available crew account") do
  @password = "synthetic-test-password"
  @organization = Organization.create!(name: "Aurora Live")
  @production = @organization.productions.create!(
    name: "Harbour Lights Live", venue: "Harbour Theatre", show_date: Date.current, crew_call_at: Time.current
  )
  @manager = User.create!(email: "pm.aurora@example.test", password: @password)
  @crew = User.create!(email: "crew.aurora@example.test", password: @password)
  @organization.memberships.create!(user: @manager, role: :production_manager)
  @organization.memberships.create!(user: @crew, role: :crew_member)
end

When("the manager adds the crew member to the show") do
  sign_in_through_form(@manager)
  click_link @organization.name
  click_link @production.name
  click_link "Crew list"
  select @crew.email, from: "Crew account"
  fill_in "Name on crew list (optional)", with: "Angus"
  select "Audio", from: "Department (optional)"
  fill_in "Position (optional)", with: "FOH Engineer"
  click_button "Add crew member"
  assert_text "1 crew member"
  assert_text "FOH Engineer"
end

When("the manager assigns the crew member an audio task") do
  click_link "Checklist"
  fill_in "Task name", with: "Check RF microphones"
  select "Audio", from: "Department"
  select "Angus", from: "Assign to"
  click_button "Add task"
  assert_text "Task added."
end

When("the crew member signs in and completes the task") do
  click_button "Sign out"
  sign_in_through_form(@crew)
  click_link @organization.name
  click_link @production.name
  click_link "Checklist"
  within(find("li", text: "Check RF microphones")) { click_button "Mark complete" }
  assert_text "Task completed."
end

Then("the manager sees the task marked completed") do
  click_button "Sign out"
  sign_in_through_form(@manager)
  click_link @organization.name
  click_link @production.name
  click_link "Checklist"
  within(find("li", text: "Check RF microphones")) do
    assert_text "Completed"
    assert_text "Assigned to Angus"
  end
end
