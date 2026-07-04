# frozen_string_literal: true

FactoryBot.define do
  factory :auth_token do
    token { 'MyString' }
    user { nil }
  end
end
