Feature: Expense Claims
  As a society member or officer
  I want to manage expense claims within my society
  So that society funds stay accurate

  Background:
    Given a society "CS Society" with budget HK$1000
    And a member "bob@cuhk.edu.hk" of "CS Society"
    And an officer "alice@cuhk.edu.hk" of "CS Society"

  Scenario: Member submits a claim
    Given I am logged in as "bob@cuhk.edu.hk"
    When I visit the new claim page
    And I fill in "Title" with "Textbook"
    And I fill in "Amount" with "45"
    And I fill in "Receipt URL/ref" with "REC-100"
    And I press "Submit"
    Then I should see "Claim submitted successfully"

  Scenario: Officer cannot approve their own claim
    Given a submitted claim "Own" for HK$200 by "alice@cuhk.edu.hk"
    And I am logged in as "alice@cuhk.edu.hk"
    When I visit the claims page
    And I click "Approve" for claim "Own"
    Then I should see "You cannot approve your own claim."

  Scenario: Officer approves a member's claim exactly once
    Given a submitted claim "Books" for HK$200 by "bob@cuhk.edu.hk"
    And I am logged in as "alice@cuhk.edu.hk"
    When I visit the claims page
    And I click "Approve" for claim "Books"
    Then the "CS Society" budget should be HK$800