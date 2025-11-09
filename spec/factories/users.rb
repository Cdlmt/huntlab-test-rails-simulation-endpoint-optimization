# frozen_string_literal: true

FactoryBot.define do
  factory :user do
    name { Faker::Name.name }
    email { Faker::Internet.email }
    risk_profile { %w[conservative moderate aggressive].sample }
  end
end

