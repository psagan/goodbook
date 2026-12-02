# frozen_string_literal: true

class Reminder < ApplicationRecord
  PAYLOAD_KEYS = %w[to subject body].freeze

  belongs_to :borrowing

  enum :kind, {
    three_days_before: "three_days_before",
    on_due_date: "on_due_date"
  }, validate: true

  validates :kind, uniqueness: { scope: :borrowing_id }
  validates :sent_at, presence: true
  validates :payload, presence: true

  validate :payload_has_required_keys

  private

  def payload_has_required_keys
    return if payload.blank?

    missing_keys = PAYLOAD_KEYS - payload.stringify_keys.keys
    return if missing_keys.empty?

    errors.add(:payload, "must include #{missing_keys.to_sentence}")
  end
end
