# frozen_string_literal: true

FactoryBot.define do
  factory :investment do
    association :user
    name { "#{Faker::Finance.stock_market} Investment" }
    amount { Faker::Number.between(from: 1000, to: 50000) }
    investment_type { %w[stocks bonds real_estate crypto savings].sample }
  end
end

