# frozen_string_literal: true

class Reader < ApplicationRecord
  include SixDigitCodeValidatable

  has_many :borrowings, dependent: :restrict_with_error

  validates_six_digit_code :card_number
  validates :name, presence: true

  validates :email,
    presence: true,
    uniqueness: { case_sensitive: false },
    format: { with: URI::MailTo::EMAIL_REGEXP }

  before_validation :normalize_email

  private

  def normalize_email
    self.email = email.to_s.downcase.strip.presence
  end
end
