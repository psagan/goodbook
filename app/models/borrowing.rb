# frozen_string_literal: true

class Borrowing < ApplicationRecord
  LOAN_PERIOD = 30.days

  belongs_to :book
  belongs_to :reader
  has_many :reminders, dependent: :destroy

  validates :borrowed_at, :due_on, presence: true

  validate :returned_at_not_before_borrowed_at
  validate :due_on_matches_loan_period

  scope :open, -> { where(returned_at: nil) }

  def open?
    returned_at.nil?
  end

  private

  def returned_at_not_before_borrowed_at
    return if returned_at.blank? || borrowed_at.blank?
    return if returned_at >= borrowed_at

    errors.add(:returned_at, "must be on or after borrowed_at")
  end

  def due_on_matches_loan_period
    return if borrowed_at.blank? || due_on.blank?

    expected_due_on = borrowed_at.to_date + LOAN_PERIOD
    return if due_on == expected_due_on

    errors.add(:due_on, "must be 30 days after borrowed_at")
  end
end
