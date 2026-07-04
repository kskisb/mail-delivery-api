FactoryBot.define do
  factory :auth_token do
    token { "MyString" }
    user { nil }
  end
end
