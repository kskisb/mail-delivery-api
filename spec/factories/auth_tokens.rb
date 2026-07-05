# frozen_string_literal: true

FactoryBot.define do
  factory :auth_token do
    user
    expires_at { 30.days.from_now }

    trait :expired do
      expires_at { 1.day.ago }
    end
  end
end
