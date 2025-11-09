# frozen_string_literal: true

# Seed data to demonstrate N+1 query problem
puts "Seeding database..."

# Create a user with many investments to expose N+1 issue
user = User.create!(
  name: "Jean Dupont",
  email: "jean.dupont@example.com",
  risk_profile: "moderate"
)

# Create 20 investments to make N+1 obvious in logs
investment_types = ["stocks", "bonds", "real_estate", "crypto", "savings"]
20.times do |i|
  Investment.create!(
    user: user,
    name: "Investment #{i + 1}",
    amount: rand(1000..50000),
    investment_type: investment_types.sample
  )
end

puts "Created user: #{user.email}"
puts "Created #{user.investments.count} investments"
puts "Total investment value: €#{user.investments.sum(:amount).to_i}"
puts "\nUser ID for testing: #{user.id}"
puts "Use header: X-User-Id: #{user.id}"

