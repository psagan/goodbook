# frozen_string_literal: true

FactoryBot.define do
  factory :reminder do
    borrowing
    kind { :three_days_before }
    sent_at { Faker::Time.between(from: 30.days.ago, to: Time.zone.now) }
    payload do
      {
        "to" => borrowing.reader.email,
        "subject" => Faker::Lorem.sentence(word_count: 4),
        "body" => Faker::Lorem.paragraph(sentence_count: 2)
      }
    end
  end
end
