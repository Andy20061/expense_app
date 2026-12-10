
FactoryBot.define do
  factory :society do
    sequence(:name) { |n| "Society #{n}" }
    budget { 1000 }
  end

  factory :user do
    sequence(:email) { |n| "user#{n}@example.com" }
    name     { "Test User" }
    password { "password123" }
    role     { "member" }
    society
  end

  factory :claim do
    sequence(:title) { |n| "Claim #{n}" }
    amount  { 50 }
    receipt { "REC-001" }
    status  { "submitted" }
    user
    society
  end
end