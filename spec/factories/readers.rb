# frozen_string_literal: true

FactoryBot.define do
  factory :reader do
    sequence(:card_number) { |n| format("%06d", 100_000 + n) }
    name { Faker::Name.name }
    email { Faker::Internet.unique.email }
  end
end
