# frozen_string_literal: true

FactoryBot.define do
  factory :borrowing do
    book
    reader
    borrowed_at { Faker::Time.between(from: 60.days.ago, to: Time.zone.now) }
    due_on { borrowed_at.to_date + Borrowing::LOAN_PERIOD }

    trait :returned do
      returned_at { borrowed_at + 5.days }
    end
  end
end
