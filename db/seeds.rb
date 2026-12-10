# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
[Claim, User, Society].each(&:delete_all)

cs = Society.create!(name: "CS Society", budget: 1000)
ee = Society.create!(name: "EE Society", budget:  500)

alice = User.create!(name: "Alice", email: "alice@cuhk.edu.hk", password: "password123", role: "officer", society: cs)
bob   = User.create!(name: "Bob",   email: "bob@cuhk.edu.hk",   password: "password123", role: "member",  society: cs)
cara  = User.create!(name: "Cara",  email: "cara@cuhk.edu.hk",  password: "password123", role: "officer", society: ee)
dan   = User.create!(name: "Dan",   email: "dan@cuhk.edu.hk",   password: "password123", role: "member",  society: ee)

Claim.create!(title: "Printer paper", amount:  200, user: bob,  society: cs, receipt: "REC-001")
Claim.create!(title: "Pizza night",   amount:  500, user: bob,  society: cs, receipt: "REC-002")
Claim.create!(title: "Breadboard",    amount:   80, user: dan,  society: ee, receipt: "REC-003")

puts "Seeded. All passwords: password123"