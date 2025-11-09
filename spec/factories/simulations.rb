# frozen_string_literal: true

FactoryBot.define do
  factory :simulation do
    association :user
    goal { %w[retirement real_estate education general].sample }
    input_data { { current_investments: 50000, risk_profile: "moderate" } }
    result_data do
      {
        projected_savings: 75000,
        tax_reduction: 11250,
        recommendation: "Optimize your portfolio"
      }
    end
  end
end

