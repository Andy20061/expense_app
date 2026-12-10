# features/step_definitions/claims_steps.rb

Given("a society {string} with budget HK${int}") do |name, dollars|
  @societies ||= {}
  @societies[name] = Society.create!(name: name, budget: dollars)
end

Given("a member {string} of {string}") do |email, society_name|
  Society.find_by!(name: society_name).users.create!(
    name: "Member", email: email, password: "password123", role: "member"
  )
end

Given("an officer {string} of {string}") do |email, society_name|
  Society.find_by!(name: society_name).users.create!(
    name: "Officer", email: email, password: "password123", role: "officer"
  )
end

Given("a submitted claim {string} for HK${int} by {string}") do |title, dollars, email|
  user = User.find_by!(email: email)
  Claim.create!(title: title, amount: dollars, receipt: "REC-X",
                user: user, society: user.society, status: "submitted")
end

Given("I am logged in as {string}") do |email|
  visit login_path
  fill_in "email",    with: email
  fill_in "password", with: "password123"
  click_button "Sign in"
end

When("I visit the new claim page") { visit new_claim_path }

When("I fill in {string} with {string}") do |label, value|
  fill_in label, with: value
end

When("I press {string}") { |button| click_button button }

When("I visit the claims page") { visit claims_path }

When("I click {string} for claim {string}") do |button, title|
  within("tr", text: title) { click_button button }
end

Then("I should see {string}") { |text| expect(page).to have_content(text) }

Then("the {string} budget should be HK${int}") do |name, dollars|
  expect(Society.find_by!(name: name).reload.budget).to eq(BigDecimal(dollars.to_s))
end